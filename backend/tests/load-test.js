// Load Testing Script for k6
// Simulates 100 concurrent users for 5 minutes

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Rate } from 'k6/metrics';

const errorRate = new Rate('errors');

export const options = {
    stages: [
        { duration: '1m', target: 20 },   // Ramp up to 20 users
        { duration: '3m', target: 100 },  // Stay at 100 users
        { duration: '1m', target: 0 },    // Ramp down
    ],
    thresholds: {
        http_req_duration: ['p(95)<500'], // 95% of requests < 500ms
        errors: ['rate<0.1'],             // Error rate < 10%
    },
};

const BASE_URL = __ENV.API_BASE_URL || 'http://localhost:8000';

export default function () {
    // Test 1: Health Check
    let res = http.get(`${BASE_URL}/health`);
    check(res, {
        'health check status 200': (r) => r.status === 200,
    }) || errorRate.add(1);

    sleep(1);

    // Test 2: List Exams (Unauthenticated)
    res = http.get(`${BASE_URL}/rest/v1/exams?select=*`, {
        headers: {
            'apikey': __ENV.SUPABASE_ANON_KEY,
            'Authorization': `Bearer ${__ENV.SUPABASE_ANON_KEY}`,
        },
    });
    check(res, {
        'list exams status 200': (r) => r.status === 200,
        'response time < 200ms': (r) => r.timings.duration < 200,
    }) || errorRate.add(1);

    sleep(2);

    // Test 3: Leaderboard (Redis)
    res = http.get(`${BASE_URL}/rest/v1/rpc/get_leaderboard`, {
        headers: {
            'apikey': __ENV.SUPABASE_ANON_KEY,
            'Authorization': `Bearer ${__ENV.SUPABASE_ANON_KEY}`,
        },
    });
    check(res, {
        'leaderboard status 200': (r) => r.status === 200,
        'leaderboard response < 100ms': (r) => r.timings.duration < 100,
    }) || errorRate.add(1);

    sleep(1);
}
