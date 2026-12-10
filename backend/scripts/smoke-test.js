// Uji cepat semua endpoint. Jalankan server dulu (npm start), lalu:  npm test
// Opsional: BASE=http://localhost:3000/api npm test
const BASE = process.env.BASE || 'http://localhost:3000/api';
let pass = 0, fail = 0;

function check(name, cond, extra) {
  if (cond) { pass++; console.log('  ok   ' + name); }
  else { fail++; console.log('  GAGAL ' + name + (extra ? '  -> ' + JSON.stringify(extra) : '')); }
}
async function call(method, path, { token, json, form } = {}) {
  const headers = {};
  if (token) headers.Authorization = 'Bearer ' + token;
  let body;
  if (json) { headers['Content-Type'] = 'application/json'; body = JSON.stringify(json); }
  if (form) body = form;
  const res = await fetch(BASE + path, { method, headers, body });
  let data = null;
  try { data = await res.json(); } catch (_) { /* kosong */ }
  return { status: res.status, data };
}
const png = () => new Blob([Buffer.from('89504e470d0a1a0a', 'hex')], { type: 'application/octet-stream' });

(async () => {
  console.log('Kesehatan');
  let r = await call('GET', '/health');
  check('GET /health', r.status === 200 && r.data.ok);

  console.log('Auth');
  r = await call('POST', '/auth/login', { json: { login: 'admin@aksesku.test', password: 'admin12345' } });
  check('login admin (email)', r.status === 200 && r.data.user.role === 'admin' && r.data.token);
  const admin = r.data.token;
  r = await call('POST', '/auth/login', { json: { login: 'user', password: 'user12345' } });
  check('login user (username)', r.status === 200 && r.data.user.name === 'Pengguna Demo');
  const user = r.data.token;
  r = await call('POST', '/auth/login', { json: { login: 'user', password: 'user12345', role: 'admin' } });
  check('akun user lewat tab admin -> 403', r.status === 403);
  r = await call('POST', '/auth/login', { json: { login: 'admin', password: 'admin12345', role: 'user' } });
  check('akun admin lewat tab pengguna -> 403', r.status === 403);
  r = await call('POST', '/auth/login', { json: { login: 'admin', password: 'admin12345', role: 'admin' } });
  check('admin lewat tab admin -> 200', r.status === 200);
  r = await call('POST', '/auth/login', { json: { login: 'user', password: 'salah-salah' } });
  check('login salah -> 401', r.status === 401);
  const mail = `uji${Date.now()}@aksesku.test`;
  r = await call('POST', '/auth/register', { json: { name: 'Penguji', email: mail, password: 'rahasia123' } });
  check('register', r.status === 201 && r.data.token);
  const fresh = r.data.token;
  r = await call('POST', '/auth/register', { json: { name: 'Penguji', email: mail, password: 'rahasia123' } });
  check('register email ganda -> 422', r.status === 422);
  r = await call('POST', '/auth/register', { json: { name: 'A', email: 'x', password: '1' } });
  check('register tidak valid -> 422 + errors', r.status === 422 && r.data.errors.password);
  r = await call('GET', '/auth/me', { token: user });
  check('GET /auth/me', r.status === 200 && r.data.user.email === 'user@aksesku.test');
  r = await call('GET', '/auth/me');
  check('tanpa token -> 401', r.status === 401);

  console.log('Tempat');
  r = await call('GET', '/places');
  check('GET /places (8 tempat)', r.status === 200 && r.data.data.length >= 8, r.data && r.data.data && r.data.data.length);
  const tp = r.data.data.find((p) => p.name === 'Tunjungan Plaza');
  check('bentuk data tempat', tp && tp.facilities.length === 3 && tp.reviews.length === 2 && tp.needs.includes('wheelchair') && tp.rating === 4.5 && tp.review_count === 2, tp);
  r = await call('GET', '/places?need=deaf');
  check('filter need=deaf', r.data.data.length === 3 && r.data.data.every((p) => p.needs.includes('deaf')), r.data.data.map((p) => p.name));
  r = await call('GET', '/places?type=Lift');
  check('filter type=Lift', r.data.data.length === 4, r.data.data.map((p) => p.name));
  r = await call('GET', '/places?q=bungkul');
  check('cari "bungkul"', r.data.data.length === 1 && r.data.data[0].name === 'Taman Bungkul');
  r = await call('GET', '/places?lat=-7.2575&lng=112.7521');
  check('urut jarak (distance_km)', r.data.data[0].distance_km != null && r.data.data[0].distance_km <= r.data.data[1].distance_km);
  r = await call('GET', '/places/3');
  check('GET /places/3', r.status === 200 && r.data.data.name === 'RSUD Dr. Soetomo');
  r = await call('GET', '/places/9999');
  check('tempat tak ada -> 404', r.status === 404);

  console.log('Favorit & ulasan');
  r = await call('GET', '/favorites', { token: user });
  check('GET /favorites (2,3,4)', r.status === 200 && r.data.place_ids.join() === '2,3,4', r.data);
  r = await call('POST', '/places/5/favorite', { token: user });
  check('toggle favorit -> true', r.data.is_favorite === true);
  r = await call('POST', '/places/5/favorite', { token: user });
  check('toggle favorit -> false', r.data.is_favorite === false);
  r = await call('POST', '/places/5/favorite');
  check('favorit tanpa login -> 401', r.status === 401);
  r = await call('POST', '/places/6/reviews', { token: user, json: { rating: 5, comment: 'Pintu lebar, nyaman.' } });
  check('tulis ulasan', r.status === 201 && r.data.data.review_count === 1 && r.data.data.rating === 5);
  r = await call('POST', '/places/6/reviews', { token: user, json: { rating: 3, comment: 'Diperbarui.' } });
  check('ulasan kedua = memperbarui', r.data.data.review_count === 1 && r.data.data.rating === 3);
  r = await call('POST', '/places/6/reviews', { token: user, json: { rating: 9 } });
  check('rating 9 -> 422', r.status === 422);

  console.log('Tambah tempat / fasilitas');
  let f = new FormData();
  f.append('name', 'Taman Flora'); f.append('category', 'Taman'); f.append('address', 'Jl. Manyar Kertoarjo');
  f.append('needs', 'wheelchair,elderly'); f.append('facilities', JSON.stringify([{ type: 'Ramp', note: 'Ramp di gerbang utama' }, { type: 'Lift', note: '' }]));
  f.append('photo', png(), 'foto.png');
  r = await call('POST', '/places', { token: fresh, form: f });
  check('POST /places (multipart + foto)', r.status === 201 && r.data.data.verified === false && /\/uploads\/.+\.png$/.test(r.data.data.photo_url || ''), r.data);
  const newPlace = r.data.data && r.data.data.id;
  f = new FormData(); f.append('name', 'X'); f.append('category', 'Taman'); f.append('address', 'a');
  r = await call('POST', '/places', { token: fresh, form: f });
  check('tempat tidak lengkap -> 422', r.status === 422 && r.data.errors.name);
  f = new FormData(); f.append('place_id', '2'); f.append('type', 'Ramp'); f.append('description', 'Ramp utara'); f.append('cond', 'baik');
  f.append('photo', new Blob([Buffer.from('x')]), 'virus.exe');
  r = await call('POST', '/facilities', { token: user, form: f });
  check('unggah .exe ditolak', r.status === 422, r.data);
  f = new FormData(); f.append('place_id', '2'); f.append('type', 'Penanda suara'); f.append('description', 'Penanda suara di gerbang'); f.append('cond', 'baik');
  r = await call('POST', '/facilities', { token: user, form: f });
  check('POST /facilities', r.status === 201 && r.data.data.status === 'pending');

  console.log('Laporan');
  f = new FormData(); f.append('place_id', '3'); f.append('facility_type', 'Lift'); f.append('problem', 'damaged'); f.append('description', 'pendek');
  r = await call('POST', '/reports', { token: user, form: f });
  check('laporan <10 karakter -> 422', r.status === 422 && r.data.errors.description);
  f = new FormData(); f.append('place_id', '3'); f.append('facility_type', 'Lift'); f.append('problem', 'damaged'); f.append('description', 'Tombol lift lantai 3 tidak berfungsi sama sekali.');
  f.append('photo', png(), 'bukti.jpg');
  r = await call('POST', '/reports', { token: user, form: f });
  check('POST /reports', r.status === 201 && r.data.data.status === 'dikirim' && r.data.data.by === 'Pengguna Demo', r.data);
  const reportId = r.data.data && r.data.data.id;
  r = await call('GET', '/my-reports', { token: user });
  check('GET /my-reports (milik sendiri)', r.status === 200 && r.data.data.length === 5 && r.data.data.every((x) => x.by === 'Pengguna Demo'), r.data.data.map((x) => x.by));
  check('laporan terbaru di atas', r.data.data[0].id === reportId);

  console.log('Admin');
  r = await call('GET', '/admin/stats', { token: user });
  check('admin/stats oleh user -> 403', r.status === 403);
  r = await call('GET', '/admin/stats', { token: admin });
  check('GET /admin/stats', r.status === 200 && r.data.places >= 8 && Array.isArray(r.data.top_reported), r.data);
  r = await call('GET', '/admin/facilities/pending', { token: admin });
  check('GET /admin/facilities/pending', r.status === 200 && r.data.data.length >= 3 && r.data.data[0].type, r.data.data && r.data.data.length);
  const pend = r.data.data.find((x) => x.place_id === newPlace && x.type === 'Ramp');
  check('antrean memuat fasilitas tempat baru', !!pend);
  r = await call('PUT', `/admin/facilities/${pend.id}/verify`, { token: admin });
  check('verify fasilitas', r.status === 200);
  r = await call('GET', `/places/${newPlace}`);
  check('tempat baru terverifikasi + foto', r.data.data.verified === true && r.data.data.facilities.length === 1 && r.data.data.checked === 'hari ini', r.data.data);
  const pend2 = (await call('GET', '/admin/facilities/pending', { token: admin })).data.data.find((x) => x.place_id === newPlace);
  r = await call('PUT', `/admin/facilities/${pend2.id}/reject`, { token: admin, json: { reason: 'Foto tidak jelas' } });
  check('reject fasilitas', r.status === 200);
  r = await call('PUT', `/admin/facilities/${pend2.id}/reject`, { token: admin, json: {} });
  check('reject dua kali -> 404', r.status === 404);
  r = await call('GET', '/admin/reports', { token: admin });
  check('GET /admin/reports', r.status === 200 && r.data.data.length >= 6);
  r = await call('PUT', `/admin/reports/${reportId}/status`, { token: admin, json: { status: 'diteruskan', note: 'Sudah diteruskan ke pengelola.' } });
  check('ubah status laporan', r.status === 200 && r.data.data.status === 'diteruskan' && r.data.data.note.startsWith('Sudah'));
  // laporan seed #1 (Ramp RSUD, facility terhubung): "selesai" -> fasilitas kembali baik
  r = await call('PUT', '/admin/reports/3/status', { token: admin, json: { status: 'selesai' } });
  check('selesai -> kondisi fasilitas kembali baik', r.status === 200);
  r = await call('GET', '/places/2');
  check('guiding block Taman Bungkul = baik', r.data.data.facilities.find((x) => x.type === 'Guiding block').cond === 'baik');
  r = await call('PUT', '/admin/reports/1/status', { token: admin, json: { status: 'diverifikasi' } });
  r = await call('GET', '/places/3');
  check('diverifikasi -> ramp RSUD tetap rusak', r.data.data.facilities.find((x) => x.type === 'Ramp').cond === 'rusak');
  r = await call('PUT', `/admin/reports/${reportId}/status`, { token: admin, json: { status: 'ngawur' } });
  check('status ngawur -> 422', r.status === 422);

  console.log('Master');
  r = await call('GET', '/master');
  check('GET /master', r.data.access_needs.length === 4 && r.data.facility_types.length === 8);
  r = await call('GET', '/tidak-ada');
  check('rute asing -> 404 JSON', r.status === 404 && r.data.message);

  console.log(`\n${pass} lulus, ${fail} gagal`);
  process.exit(fail ? 1 : 0);
})().catch((e) => { console.error('Gagal menjalankan uji:', e.message); process.exit(1); });
