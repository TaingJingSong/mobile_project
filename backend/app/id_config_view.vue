<template>
  <div>
    <div class="card">
      <div class="px-6 py-4 border-b border-base-700 flex items-center justify-between">
        <div>
          <h2 class="font-semibold">ID Configuration</h2>
          <p class="text-xs text-gray-500 mt-0.5">Manage auto-generated ID prefixes and padding for each table</p>
        </div>
        <button class="btn-ghost btn-sm" @click="load">↻ Refresh</button>
      </div>

      <!-- Table -->
      <div class="overflow-x-auto">
        <table class="w-full" v-if="configs.length">
          <thead>
            <tr>
              <th class="th">Table</th>
              <th class="th">Prefix</th>
              <th class="th">Padding</th>
              <th class="th">Next ID Preview</th>
              <th class="th">Actions</th>
            </tr>
          </thead>
          <tbody>
            <tr v-for="cfg in configs" :key="cfg.table" class="hover:bg-white/[0.02] transition-colors">
              <td class="td">
                <span class="font-mono text-sm text-gray-300">{{ cfg.table }}</span>
              </td>
              <td class="td">
                <span class="badge-purple font-mono">{{ cfg.prefix }}</span>
              </td>
              <td class="td">
                <span class="text-gray-300">{{ cfg.padding }} digits</span>
              </td>
              <td class="td">
                <span class="font-mono text-accent text-sm">{{ cfg.example }}</span>
              </td>
              <td class="td">
                <button class="btn btn-ghost btn-sm" @click="openEdit(cfg)">Edit</button>
              </td>
            </tr>
          </tbody>
        </table>
        <div v-else-if="loading" class="flex justify-center py-16">
          <div class="w-6 h-6 border-2 border-base-700 border-t-accent rounded-full animate-spin" />
        </div>
      </div>
    </div>

    <!-- Edit Modal -->
    <AppModal v-model="showEdit" :title="`Edit ID Config — ${editTarget?.table}`" width="440px">
      <div v-if="editTarget" class="space-y-5">

        <div class="bg-base-800 rounded-xl p-4 border border-base-700 space-y-1">
          <div class="text-xs text-gray-500 font-mono uppercase tracking-wider">Current Preview</div>
          <div class="font-mono text-2xl text-accent font-bold">{{ editTarget.example }}</div>
        </div>

        <div>
          <label class="label">Prefix</label>
          <input
            v-model="editForm.prefix"
            class="input font-mono uppercase"
            placeholder="USER"
            maxlength="8"
            @input="editForm.prefix = editForm.prefix.toUpperCase()"
          />
          <div class="text-xs text-gray-500 mt-1">Letters only. Must be unique across all tables.</div>
        </div>

        <div>
          <label class="label">Padding (number of digits)</label>
          <div class="flex items-center gap-3">
            <input v-model.number="editForm.padding" type="range" min="2" max="10" class="flex-1 accent-yellow-400" />
            <span class="font-mono text-accent text-lg w-6 text-center">{{ editForm.padding }}</span>
          </div>
          <div class="text-xs text-gray-500 mt-1">
            Preview: <span class="font-mono text-accent">{{ previewId }}</span>
          </div>
        </div>

        <div class="bg-coral/10 border border-coral/20 rounded-lg px-4 py-3 text-xs text-coral leading-relaxed">
          ⚠️ <strong>Warning:</strong> Changing the prefix on a table that already has data will cause new IDs
          to start from 1 under the new prefix. Only change this on empty tables.
        </div>
      </div>

      <template #footer>
        <button class="btn btn-ghost btn-sm" @click="showEdit = false">Cancel</button>
        <button class="btn-primary btn-sm" :disabled="saving" @click="handleSave">
          <span v-if="saving" class="w-3 h-3 border border-base-950 border-t-transparent rounded-full animate-spin" />
          Save
        </button>
      </template>
    </AppModal>
  </div>
</template>

<script setup>
import { ref, computed, onMounted } from 'vue'
import AppModal from '@/components/ui/AppModal.vue'
import axios from '@/api/axios'
import { useToastStore } from '@/stores/toast'

const toast   = useToastStore()
const configs = ref([])
const loading = ref(false)
const saving  = ref(false)
const showEdit    = ref(false)
const editTarget  = ref(null)
const editForm    = ref({ prefix: '', padding: 4 })

const previewId = computed(() => {
  if (!editForm.value.prefix) return '—'
  return `${editForm.value.prefix.toUpperCase()}${'1'.padStart(editForm.value.padding, '0')}`
})

async function load() {
  loading.value = true
  try {
    const { data } = await axios.get('/admin/id-config')
    configs.value = data
  } catch { toast.error('Failed to load ID config') }
  finally { loading.value = false }
}

function openEdit(cfg) {
  editTarget.value = { ...cfg }
  editForm.value = { prefix: cfg.prefix, padding: cfg.padding }
  showEdit.value = true
}

async function handleSave() {
  saving.value = true
  try {
    const { data } = await axios.patch(`/admin/id-config/${editTarget.value.table}`, editForm.value)
    const idx = configs.value.findIndex(c => c.table === data.table)
    if (idx !== -1) configs.value[idx] = data
    toast.success(`ID config updated for ${data.table}`)
    showEdit.value = false
  } catch(e) {
    toast.error(e.response?.data?.detail || 'Update failed')
  } finally {
    saving.value = false
  }
}

onMounted(load)
</script>