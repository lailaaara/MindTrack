const http = require('http');
const app = require('../src/index');

let server;
const PORT = 5055;

function request(options, body = null) {
  return new Promise((resolve, reject) => {
    const req = http.request(
      {
        hostname: 'localhost',
        port: PORT,
        headers: {
          'Content-Type': 'application/json',
          ...(options.headers || {})
        },
        ...options
      },
      (res) => {
        let data = '';
        res.on('data', (chunk) => (data += chunk));
        res.on('end', () => {
          let parsed;
          try {
            parsed = JSON.parse(data);
          } catch (e) {
            parsed = data;
          }
          resolve({ status: res.statusCode, data: parsed });
        });
      }
    );

    req.on('error', (err) => reject(err));
    if (body) {
      req.write(typeof body === 'string' ? body : JSON.stringify(body));
    }
    req.end();
  });
}

async function runTests() {
  console.log('🧪 Memulai Pengujian Otomatis RESTful API MindTrack...\n');

  server = app.listen(PORT, async () => {
    let passed = 0;
    let failed = 0;

    const assert = (condition, testName) => {
      if (condition) {
        console.log(`  ✅ PASS: ${testName}`);
        passed++;
      } else {
        console.error(`  ❌ FAIL: ${testName}`);
        failed++;
      }
    };

    try {
      // 1. Health check
      console.log('[1/5] Health Check & Root:');
      const rootRes = await request({ path: '/', method: 'GET' });
      assert(rootRes.status === 200 && rootRes.data.status === 'OK', 'GET / returns 200 OK');

      const healthRes = await request({ path: '/api/health', method: 'GET' });
      assert(healthRes.status === 200 && healthRes.data.status === 'healthy', 'GET /api/health returns 200 healthy');

      // 2. Focus Sessions
      console.log('\n[2/5] Focus Sessions CRUD:');
      const getSessionsRes = await request({ path: '/api/sessions', method: 'GET' });
      assert(getSessionsRes.status === 200 && Array.isArray(getSessionsRes.data.data), 'GET /api/sessions returns list');

      const createSessionRes = await request(
        { path: '/api/sessions', method: 'POST' },
        {
          activity_name: 'Testing API Endpoint',
          duration_minutes: 40,
          target_duration_minutes: 45,
          concentration_level: 5,
          notes: 'Test note for verification'
        }
      );
      assert(
        createSessionRes.status === 201 && createSessionRes.data.data.activity_name === 'Testing API Endpoint',
        'POST /api/sessions creates new session'
      );
      const createdSessionId = createSessionRes.data.data.id;

      const getSessionByIdRes = await request({ path: `/api/sessions/${createdSessionId}`, method: 'GET' });
      assert(getSessionByIdRes.status === 200 && getSessionByIdRes.data.data.id === createdSessionId, 'GET /api/sessions/:id returns detail');

      const updateSessionRes = await request(
        { path: `/api/sessions/${createdSessionId}`, method: 'PUT' },
        { activity_name: 'Testing API Endpoint Updated', notes: 'Updated note' }
      );
      assert(
        updateSessionRes.status === 200 && updateSessionRes.data.data.activity_name === 'Testing API Endpoint Updated',
        'PUT /api/sessions/:id updates session'
      );

      const deleteSessionRes = await request({ path: `/api/sessions/${createdSessionId}`, method: 'DELETE' });
      assert(deleteSessionRes.status === 200, 'DELETE /api/sessions/:id deletes session');

      // 3. Habits & Habit Logs
      console.log('\n[3/5] Habits & Habit Logs CRUD:');
      const getHabitsRes = await request({ path: '/api/habits', method: 'GET' });
      assert(getHabitsRes.status === 200 && Array.isArray(getHabitsRes.data.data), 'GET /api/habits returns list');

      const createHabitRes = await request(
        { path: '/api/habits', method: 'POST' },
        {
          title: 'Review Modul PPB',
          description: 'Membaca materi mingguan',
          target_count: 1,
          frequency: 'daily',
          category: 'Belajar',
          color: '#0A2540'
        }
      );
      assert(
        createHabitRes.status === 201 && createHabitRes.data.data.title === 'Review Modul PPB',
        'POST /api/habits creates new habit'
      );
      const createdHabitId = createHabitRes.data.data.id;

      const getHabitByIdRes = await request({ path: `/api/habits/${createdHabitId}`, method: 'GET' });
      assert(getHabitByIdRes.status === 200 && getHabitByIdRes.data.data.id === createdHabitId, 'GET /api/habits/:id returns detail');

      const logHabitRes = await request(
        { path: '/api/habit-logs', method: 'POST' },
        { habit_id: createdHabitId, toggle: true, notes: 'Berhasil diselesaikan hari ini' }
      );
      assert(logHabitRes.status === 201 && logHabitRes.data.data.completed_today === true, 'POST /api/habit-logs logs completion');

      const getHabitLogsRes = await request({ path: `/api/habit-logs?habit_id=${createdHabitId}`, method: 'GET' });
      assert(getHabitLogsRes.status === 200 && getHabitLogsRes.data.data.length > 0, 'GET /api/habit-logs returns list');

      const deleteHabitRes = await request({ path: `/api/habits/${createdHabitId}`, method: 'DELETE' });
      assert(deleteHabitRes.status === 200, 'DELETE /api/habits/:id deletes habit');

      // 4. Statistics
      console.log('\n[4/5] Statistics:');
      const statsRes = await request({ path: '/api/statistics', method: 'GET' });
      assert(
        statsRes.status === 200 &&
          statsRes.data.data.summary !== undefined &&
          Array.isArray(statsRes.data.data.daily_trend),
        'GET /api/statistics calculates real productivity summary and daily trend'
      );

      // 5. User Profile
      console.log('\n[5/5] Profile:');
      const profileRes = await request({ path: '/api/profile', method: 'GET' });
      assert(profileRes.status === 200 && profileRes.data.data.name !== undefined, 'GET /api/profile returns user info');

      console.log(`\n========================================`);
      console.log(`🏁 HASIL PENGUJIAN: ${passed} PASSED, ${failed} FAILED`);
      console.log(`========================================\n`);

      server.close();
      process.exit(failed > 0 ? 1 : 0);
    } catch (err) {
      console.error('Test error:', err);
      server.close();
      process.exit(1);
    }
  });
}

runTests();
