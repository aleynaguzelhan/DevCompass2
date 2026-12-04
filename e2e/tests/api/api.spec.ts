import {
  expect,
  test as base,
  type APIRequestContext,
  type APIResponse,
} from '@playwright/test';

import { randomUser } from '../../support/users';

/** `{basari, mesaj, veri}` zarfını doğrulayıp `veri` döndürür. */
async function data(response: APIResponse, status = 200) {
  expect(response.status(), await response.text()).toBe(status);
  const body = await response.json();
  expect(body.basari).toBe(true);
  return body.veri;
}

/** Yeni kayıt olup giriş yapmış kullanıcının istek bağlamı. */
const test = base.extend<{
  account: { user: ReturnType<typeof randomUser>; token: string };
  api: APIRequestContext;
}>({
  account: async ({ request }, use) => {
    const user = randomUser();
    await data(await request.post('/api/auth/register', { data: user }), 201);
    const { token } = await data(
      await request.post('/api/auth/login', {
        data: { eposta: user.eposta, sifre: user.sifre },
      }),
    );
    await use({ user, token });
  },
  api: async ({ playwright, baseURL, account }, use) => {
    const api = await playwright.request.newContext({
      baseURL,
      extraHTTPHeaders: { Authorization: `Bearer ${account.token}` },
    });
    await use(api);
    await api.dispose();
  },
});

const preferences = (areaId: number) => ({
  seviye: 'Başlangıç',
  hedef: 'İş bulmak',
  aktifAlanId: areaId,
  haftalikDakika: 300,
});

async function firstArea(api: APIRequestContext) {
  const areas = await data(await api.get('/api/areas'));
  return areas[0] as { id: number; ad: string };
}

test('kayıt ve giriş token döndürür', async ({ request }) => {
  const user = randomUser();
  const registered = await data(
    await request.post('/api/auth/register', { data: user }),
    201,
  );
  expect(registered.token).toBeTruthy();

  const session = await data(
    await request.post('/api/auth/login', {
      data: { eposta: user.eposta, sifre: user.sifre },
    }),
  );
  expect(session.token).toBeTruthy();
  expect(session.tokenTuru).toBe('Bearer');
  expect(session.kullanici.eposta).toBe(user.eposta);
});

test('token olmadan korumalı uçlar reddedilir', async ({ request }) => {
  for (const path of [
    '/api/users/me',
    '/api/dashboard',
    '/api/progress',
    '/api/roadmaps/1',
    '/api/roadmaps/1/pdf',
  ]) {
    const response = await request.get(path);
    expect([401, 403], `${path}: ${response.status()}`).toContain(
      response.status(),
    );
  }
  const write = await request.put('/api/progress/topics/1', {
    data: { tamamlandi: true },
  });
  expect([401, 403]).toContain(write.status());
});

test('alan listesi dolu', async ({ request }) => {
  const areas = await data(await request.get('/api/areas'));
  expect(areas.length).toBeGreaterThan(0);
  for (const area of areas) {
    expect(area.id).toEqual(expect.any(Number));
    expect(area.ad).toBeTruthy();
  }
});

test('seçilen alan profilde görünür', async ({ api }) => {
  const area = await firstArea(api);
  await data(
    await api.put('/api/users/me/preferences', { data: preferences(area.id) }),
  );

  const me = await data(await api.get('/api/users/me'));
  expect(me.aktifAlanId).toBe(area.id);
  expect(me.aktifAlan).toBe(area.ad);
  expect(me.seviye).toBe('Başlangıç');
  expect(me.hedef).toBe('İş bulmak');
  expect(me.haftalikDakika).toBe(300);
});

test('konu tamamlanınca ilerleme artar, geri alınca düşer', async ({ api }) => {
  const area = await firstArea(api);
  await data(
    await api.put('/api/users/me/preferences', { data: preferences(area.id) }),
  );
  const roadmap = await data(await api.get(`/api/roadmaps/${area.id}`));
  const topic = roadmap.konular[0];

  const dashboard = async () => data(await api.get('/api/dashboard'));
  const complete = async (tamamlandi: boolean) =>
    data(
      await api.put(`/api/progress/topics/${topic.konuId}`, {
        data: { tamamlandi },
      }),
    );

  const before = await dashboard();
  expect(before.tamamlananKonu).toBe(0);
  expect(before.ilerlemeYuzdesi).toBe(0);

  await complete(true);
  const after = await dashboard();
  expect(after.tamamlananKonu).toBeGreaterThan(before.tamamlananKonu);
  expect(after.ilerlemeYuzdesi).toBeGreaterThan(before.ilerlemeYuzdesi);

  await complete(false);
  const reverted = await dashboard();
  expect(reverted.tamamlananKonu).toBe(0);
  expect(reverted.ilerlemeYuzdesi).toBe(0);
});

test('yol haritası PDF olarak indirilir', async ({ api }) => {
  const area = await firstArea(api);
  const response = await api.get(`/api/roadmaps/${area.id}/pdf`);

  expect(response.status(), await response.text()).toBe(200);
  expect(response.headers()['content-type']).toContain('application/pdf');
  const body = await response.body();
  expect(body.subarray(0, 4).toString('ascii')).toBe('%PDF');
});
