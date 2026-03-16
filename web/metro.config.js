import { fileURLToPath } from 'url';
import { dirname } from 'path';
import { getDefaultConfig } from 'expo/metro-config.js';

// Manually define __dirname
const __filename = fileURLToPath(import.meta.url);
const __dirname = dirname(__filename);

const config = getDefaultConfig(__dirname);

// ... rest of your config
export default config;