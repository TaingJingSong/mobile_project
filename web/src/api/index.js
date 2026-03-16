const BASE_URL = process.env.EXPO_PUBLIC_API_URL || 'http://localhost:8000/v1';

const getToken = () => (typeof window !== 'undefined' ? localStorage.getItem('access_token') : null);

async function request(method, path, { body, params } = {}) {
  const url = new URL(BASE_URL + path);
  if (params) {
    Object.entries(params).forEach(([k, v]) => {
      if (v != null && v !== '') url.searchParams.set(k, v);
    });
  }
  const res = await fetch(url, {
    method,
    headers: {
      'Content-Type': 'application/json',
      ...(getToken() ? { Authorization: `Bearer ${getToken()}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  if (res.status === 401) {
    localStorage.clear();
    window.location.href = '/';
    return;
  }
  if (!res.ok) {
    const err = await res.json().catch(() => ({}));
    console.log('Error : ', err)
    throw new Error(err.message || `HTTP ${res.status}`);
  }
  return res.status === 204 ? null : res.json();
}

export const GET = (path, params, options = {}) => request("GET", path, { params, ...options });
export const POST = (path, body, options = {}) => request("POST", path, { body, ...options });
export const PATCH = (path, body, options = {}) => request("PATCH", path, { body, ...options });
export const PUT = (path, body, options = {}) => request("PUT", path, { body, ...options });
export const DELETE = (path, options = {}) => request("DELETE", path, options);

export const authApi = {
  login:          (username, password) => POST('/users/login', { username, password }),
  logout:         ()                => POST('/users/logout'),
};

export const usersApi = {
  list:       (p)      => GET('/users', p),
  me:         ()       => GET('/users/me'),
  get:        (id)     => GET(`/users/${id}`),
  create:     (d)      => POST('/users/register', d),
  update:     (id, d)  => PATCH(`/users/${id}`, d),
  delete:     (id)     => DELETE(`/users/${id}`),
  assignRole: (id, rid)=> POST(`/role/${id}/roles/${rid}`),
  removeRole: (id, rid)=> DELETE(`/role/${id}/roles/${rid}`),
  checkGoogleSignin: () => GET('/users/check_is_google_signin'),
  updatePassword:    (userId, payload) => POST(`/users/update-password?user_id=${userId}`, payload),
};

export const fileApi = {
  upload: async (file, folder, user_id, submission_id, assignment_id) => {
    const formData = new FormData();
    formData.append("file", file); 

    const res = await fetch(`${BASE_URL}/file/upload?folder=${folder}&user_id=${user_id}&submission_id=${submission_id}&assignment_id=${assignment_id}`, {
      method: "POST",
      headers: {
        Authorization: `Bearer ${localStorage.getItem("access_token")}`, 
      },
      body: formData, 
    });

    return res.json(); 
  },
};

export const rolesApi = {
  list: () => GET('/role'),
};

export const classesApi = {
  list:         (p)      => GET('/class', p),
  mobileList:   (p)      => GET('/m/list-classes', p),
  get:          (id)     => GET(`/class/${id}`),
  create:       (d)      => POST('/class', d),
  mobileCreate: (d)      => POST('/m/class', d),
  update:       (id, d)  => PATCH(`/class/${id}`, d),
  delete:       (id)     => DELETE(`/class/${id}`),
  members:      (id)     => GET(`/class/${id}/members`),
  schedules:    (id)     => GET(`/class/${id}/schedules`),
  addMember:    (id, uid)=> POST(`/class/${id}/members`, { user_id: uid }),
  removeMember: (id, uid)=> DELETE(`/class/${id}/members/${uid}`),
  updateMemberRole: (classId, memberId, role) => PUT(`/class/${classId}/member/${memberId}?role=${role}`),
};

export const attendanceApi = {
  list:       (p)           => GET('/attendance', p),
  create:     (d)           => POST('/attendance', d),
  update:     (id, d)       => PATCH(`/attendance/${id}`, d),
  bulkCreate: (d, date)     => POST(`/attendance/bulk?date=${date}`, d),
  delete:     (id)          => DELETE(`/attendance/${id}`),
};

export const assignmentsApi = {
  list:        (p)     => GET('/assignment', p),
  get:         (id)    => GET(`/assignment/${id}`),
  create:      (d)     => POST('/assignment', d),
  update:      (id, d) => PATCH(`/assignment/${id}`, d),
  delete:      (id)    => DELETE(`/assignment/${id}`),
  submissions: (id)    => GET(`/assignment/${id}/submissions`),
  createSubmission: (assignmentId, payload) =>POST(`/assignment/${assignmentId}/submissions`, payload),
  updateSubmission: (assignmentId, submissionId, payload) => PATCH(`/assignment/${assignmentId}/submissions/${submissionId}`, payload),
  deleteSubmission: (assignmentId, submissionId) => DELETE(`/assignment/${assignmentId}/submissions/${submissionId}`),
};

export const submissionsApi = {
  grade: (id, grade) => PATCH(`/submissions/${id}`, { grade }),
  delete:(id)        => DELETE(`/submissions/${id}`),
};