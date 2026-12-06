// Automated live API contract test. No credentials used: tests existence, auth guard,
// validation and JSON envelope of every endpoint the Flutter app calls.
const fs = require('fs');
const BASE = process.env.BASE || 'https://shariful5003.binarybards.online/api/v1';
const ID = '000000000000000000000000';
// [group, method, path, body, expect]  expect: 'auth' (401 w/o token), 'public' (200), 'validation' (400 on empty body)
const T = [
  ['Public', 'GET', '/plan', null, 'public'],
  ['Public', 'GET', '/disclaimer', null, 'public'],
  ['Auth', 'POST', '/user', {}, 'validation'],
  ['Auth', 'POST', '/auth/login', {}, 'validation'],
  ['Auth', 'POST', '/auth/verify-email', {}, 'validation'],
  ['Auth', 'POST', '/auth/resend-otp', {}, 'validation'],
  ['Auth', 'POST', '/auth/forget-password', {}, 'validation'],
  ['Auth', 'POST', '/auth/reset-password', {}, 'validation'],
  ['Auth', 'POST', '/auth/change-password', {}, 'auth'],
  ['Profile', 'GET', '/user/profile', null, 'auth'],
  ['Profile', 'DELETE', '/user/profile', null, 'auth'],
  ['Profile', 'GET', '/user/notification-settings', null, 'auth'],
  ['Profile', 'GET', '/user/friends', null, 'auth'],
  ['Profile', 'GET', '/user/blocked-members', null, 'auth'],
  ['Profile', 'POST', `/user/block/${ID}`, {}, 'auth'],
  ['Profile', 'GET', `/user/details/${ID}`, null, 'auth'],
  ['Match', 'GET', '/user/match-users', null, 'auth'],
  ['Match', 'POST', `/user/match-action/${ID}`, {}, 'auth'],
  ['Match', 'GET', '/user/connection-requests', null, 'auth'],
  ['Home feed', 'GET', '/user/recommended-places', null, 'auth'],
  ['Home feed', 'GET', '/user/trending-destinations', null, 'auth'],
  ['Home feed', 'GET', '/user/popular-events', null, 'auth'],
  ['Home feed', 'GET', '/user/recent-travelers', null, 'auth'],
  ['Home feed', 'GET', '/deal', null, 'auth'],
  ['Home feed', 'GET', `/deal/${ID}`, null, 'auth'],
  ['Trips', 'GET', '/trip', null, 'auth'],
  ['Trips', 'GET', '/trip/discover', null, 'auth'],
  ['Trips', 'GET', `/trip/${ID}`, null, 'auth'],
  ['Trips', 'POST', '/trip', {}, 'auth'],
  ['Events', 'GET', '/event/discover', null, 'auth'],
  ['Events', 'GET', '/event/going', null, 'auth'],
  ['Events', 'GET', '/event', null, 'auth'],
  ['Events', 'GET', `/event/${ID}`, null, 'auth'],
  ['Events', 'POST', '/event', {}, 'auth'],
  ['Events', 'POST', `/event/join/${ID}`, {}, 'auth'],
  ['Events', 'POST', `/event/leave/${ID}`, {}, 'auth'],
  ['Events', 'GET', `/event/join-members/${ID}`, null, 'auth'],
  ['Chat', 'GET', '/chat', null, 'auth'],
  ['Chat', 'GET', '/chat/unread-counts', null, 'auth'],
  ['Chat', 'POST', `/chat/${ID}`, {}, 'auth'],
  ['Chat', 'POST', '/message', {}, 'auth'],
  ['Chat', 'GET', `/message/${ID}`, null, 'auth'],
  ['Places', 'GET', '/place/filters', null, 'auth'],
  ['Places', 'GET', '/place', null, 'auth'],
  ['Places', 'GET', `/place/${ID}`, null, 'auth'],
  ['Places', 'GET', '/place/photo', null, 'auth'],
  ['Notifications', 'GET', '/notification', null, 'auth'],
  ['Notifications', 'PATCH', '/notification', {}, 'auth'],
  ['Subscription', 'GET', '/subscription', null, 'auth'],
  ['Subscription', 'POST', '/subscription/stripe', {}, 'auth'],
];

async function call(method, path, body, headers = {}) {
  const t0 = Date.now();
  try {
    const r = await fetch(BASE + path, {
      method, headers: { 'Content-Type': 'application/json', ...headers },
      body: body ? JSON.stringify(body) : undefined, signal: AbortSignal.timeout(25000),
    });
    const text = await r.text();
    let json = null; try { json = JSON.parse(text); } catch (e) {}
    return { status: r.status, ms: Date.now() - t0, ct: r.headers.get('content-type') || '', json, text };
  } catch (e) { return { status: 0, ms: Date.now() - t0, ct: '', json: null, text: String(e) }; }
}

(async () => {
  const rows = [];
  for (const [group, method, path, body, expect] of T) {
    const r = await call(method, path, body);
    const isJson = r.json !== null;
    const env = isJson && typeof r.json.success === 'boolean';
    const leak = /[A-Z]:\\|node_modules|at .*\(.*:\d+:\d+\)/.test(r.text);
    let pass, note = '';
    if (expect === 'public') { pass = r.status === 200 && env && r.json.success; note = r.json && 'data' in r.json ? (Array.isArray(r.json.data) ? `${r.json.data.length} item(s)` : typeof r.json.data === 'string' ? `${r.json.data.length} chars` : 'object') : ''; if (pass && Array.isArray(r.json.data) && r.json.data.length === 0) note = 'EMPTY (no data)'; }
    else if (expect === 'auth') { pass = r.status === 401 && isJson && env && r.json.success === false; note = r.json?.message || ''; }
    else { pass = r.status === 400 && isJson && env && r.json.success === false && Array.isArray(r.json.errorMessages); note = r.json?.message || ''; }
    if (!isJson) note = 'NOT JSON: ' + r.text.slice(0, 60).replace(/\s+/g, ' ');
    if (leak) { pass = false; note += ' [LEAKS stack/path]'; }
    rows.push({ group, method, path: path.replace(ID, ':id'), status: r.status, ms: r.ms, pass, note });
    process.stdout.write(`${pass ? 'PASS' : 'FAIL'} ${r.status} ${method} ${path}\n`);
  }
  // Extra checks
  const extra = [];
  const bad = await call('GET', '/user/profile', null, { Authorization: 'Bearer invalid.token.value' });
  extra.push(['Invalid bearer token is rejected with JSON 401', bad.status === 401 && bad.json && bad.json.success === false, `${bad.status} ${bad.json?.message || bad.text.slice(0, 50)}`]);
  const nf = await call('GET', '/this-route-does-not-exist', null);
  extra.push(['Unknown route returns JSON 404 (not HTML)', nf.status === 404 && nf.json !== null, `${nf.status} ${nf.ct}`]);
  const badj = await call('POST', '/auth/login', null, {});
  const lg = await fetch(BASE + '/auth/login', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: '{bad' }).then(async r => ({ s: r.status, t: await r.text() }));
  extra.push(['Malformed JSON body returns JSON 400', lg.s === 400 && lg.t.startsWith('{'), `${lg.s}`]);
  const nu = await call('POST', '/auth/login', { email: 'nobody.test@example.com', password: 'WrongPass1!' });
  extra.push(['Login with unknown user returns clear error', nu.status >= 400 && nu.status < 500 && nu.json && nu.json.success === false, `${nu.status} ${nu.json?.message}`]);
  const slow = rows.filter(r => r.ms > 3000).length;
  extra.push(['All responses under 3 s', slow === 0, `${slow} slow`]);
  const plan = await call('GET', '/plan'); const dis = await call('GET', '/disclaimer');
  fs.writeFileSync(process.env.OUT || 'api_results.json', JSON.stringify({ base: BASE, ran: new Date().toISOString(), rows, extra, plans: plan.json?.data, disclaimerLen: (dis.json?.data || '').length }, null, 1));
  console.log('done', rows.filter(r => r.pass).length + '/' + rows.length);
})();
