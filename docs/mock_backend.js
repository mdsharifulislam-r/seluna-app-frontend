// Local mock backend (spec-shaped) for UI testing. Test creds: tester@mock.local / Test@12345
const http = require('http');
const img = 'https://picsum.photos/seed/';
const ok = (data, extra = {}) => ({ success: true, message: 'ok', data, ...extra });
const place = (i, city, country) => ({ _id: 'p' + i, city, country, cover_image: img + city + '/400/300', travelling_soon: 3 + i });
const user = { _id: 'u1', name: 'Test Tester', email: 'tester@mock.local', image: img + 'me/200/200', is_onboarding_completed: true };
const routes = {
  'POST /auth/login': (b) => b.password === 'Test@12345' && b.email === 'tester@mock.local'
    ? [200, ok({ accessToken: 'mock.jwt.token', role: 'USER', user })]
    : [400, { success: false, code: 'INVALID_CREDENTIALS', message: 'Invalid email or password', errorMessages: [{ path: '', message: 'Invalid email or password' }] }],
  'GET /user/profile': () => [200, ok({ ...user, city: 'Dhaka', country: 'Bangladesh', bio: 'Mock profile' })],
  'GET /user/recommended-places': () => [200, ok([place(1, 'Paris', 'France'), place(2, 'Rome', 'Italy')])],
  'GET /user/trending-destinations': () => [200, ok([place(3, 'Bali', 'Indonesia'), place(4, 'Lisbon', 'Portugal')])],
  'GET /user/popular-events': () => [200, ok([{ _id: 'e1', title: 'Sunset Hike', category: 'HIKING', city: 'Bali', country: 'Indonesia', date: '2026-12-20T00:00:00.000Z', startTime: '16:00', cover_image: img + 'hike/400/300', total_joined: 12, max_joiners: 20, going_users: [{ _id: 'u2', name: 'A', image: img + 'a/60/60' }] }])],
  'GET /user/recent-travelers': () => [200, ok([{ _id: 't1', name: 'Mia', image: img + 'mia/200/200', from_city: 'Dhaka', to_city: 'Bali' }])],
  'GET /deal': () => [200, ok([{ _id: 'd1', title: 'Spa Day', image: img + 'spa/400/300', discount_percent: 20, address: 'Ubud' }])],
  'GET /notification': () => [200, ok({ unreadCount: 1, data: [
    { _id: 'n1', title: 'New connection', message: 'Mia wants to connect', filePath: 'connect', referenceId: 'u2', isRead: false, createdAt: '2026-12-05T10:00:00Z' },
    { _id: 'n2', title: 'Event reminder', message: 'Sunset Hike tomorrow', filePath: 'event', referenceId: 'e1', isRead: true, createdAt: '2026-12-04T10:00:00Z' }] })],
  'PATCH /notification': () => [200, ok({})],
  'GET /user/connection-requests': () => [200, ok([])],
};
http.createServer((q, r) => {
  const cors = { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': '*', 'Access-Control-Allow-Methods': '*', 'Content-Type': 'application/json' };
  if (q.method === 'OPTIONS') { r.writeHead(204, cors); return r.end(); }
  let body = ''; q.on('data', (c) => body += c); q.on('end', () => {
    const p = q.url.replace(/^\/api\/v1/, '').split('?')[0];
    let b = {}; try { b = JSON.parse(body || '{}'); } catch (e) {}
    const h = routes[q.method + ' ' + p];
    const [s, out] = h ? h(b) : (q.method === 'GET' ? [200, ok([])] : [200, ok({})]);
    console.log(q.method, p, s);
    r.writeHead(s, cors); r.end(JSON.stringify(out));
  });
}).listen(8766, () => console.log('mock up'));
