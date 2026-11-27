const { createClient } = require('@supabase/supabase-js');
require('dotenv').config();

const supabaseUrl = process.env.SUPABASE_URL;
const supabaseKey = process.env.SUPABASE_KEY;

let supabase = null;
let isConfigured = false;

if (
  supabaseUrl &&
  supabaseKey &&
  supabaseUrl !== 'https://your-project-id.supabase.co' &&
  !supabaseUrl.includes('your-project-id')
) {
  try {
    supabase = createClient(supabaseUrl, supabaseKey);
    isConfigured = true;
    console.log('✅ Supabase Client initialized successfully.');
  } catch (error) {
    console.error('⚠️ Failed to initialize Supabase client:', error.message);
  }
} else {
  console.log('ℹ️ Supabase credentials not set or using placeholder. Running in demo in-memory storage mode.');
}

module.exports = {
  supabase,
  isConfigured,
  defaultUserId: process.env.DEFAULT_USER_ID || '00000000-0000-0000-0000-000000000001'
};

