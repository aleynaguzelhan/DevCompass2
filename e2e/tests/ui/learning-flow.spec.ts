import { expect, test, type Locator, type Page } from '@playwright/test';

import { randomUser } from '../../support/users';

/** Flutter web metin kutusu: odak oturmadan yazılan harfler kaybolabilir. */
async function fill(page: Page, label: string, value: string) {
  const box = page.getByRole('textbox', { name: label });
  await box.click();
  await expect(box).toBeFocused();
  await box.pressSequentially(value, { delay: 20 });
  await expect(box).toHaveValue(value);
}

const button = (page: Page, name: string | RegExp) =>
  page.getByRole('button', { name }).first();

/** Mavi kartın erişilebilirlik metni: "Devam Eden Öğrenme %X …". */
const continueCard = (page: Page) =>
  page.getByRole('group', { name: /Devam Eden Öğrenme/ });

async function percent(card: Locator) {
  const label = await card.getAttribute('aria-label');
  const text = label ?? (await card.innerText());
  const match = text.match(/%(\d+)/);
  expect(match, `Yüzde okunamadı: ${text}`).not.toBeNull();
  return Number(match![1]);
}

test('yeni kullanıcı yol seçer, konu tamamlar ve yüzdesi artar', async ({
  page,
}, testInfo) => {
  const user = randomUser();
  const errors: string[] = [];
  page.on('pageerror', (error) => errors.push(error.message));

  let step = 0;
  async function shot(name: string) {
    // Geçiş animasyonu bitsin.
    await page.waitForTimeout(700);
    const file = `${String(++step).padStart(2, '0')}-${name}.png`;
    const path = testInfo.outputPath(file);
    await page.screenshot({ path });
    await testInfo.attach(file, { path, contentType: 'image/png' });
  }

  await test.step('karşılama geçilir', async () => {
    await page.goto('/');
    await expect(page.getByText('Yolunu keşfet')).toBeVisible({
      timeout: 60_000,
    });
    await shot('karsilama-1');
    await button(page, 'İleri').click();
    await expect(page.getByText('Sayfa 2 / 3')).toBeAttached();
    await shot('karsilama-2');
    await button(page, 'İleri').click();
    await expect(page.getByText('Sayfa 3 / 3')).toBeAttached();
    await shot('karsilama-3');
    await button(page, 'Başla').click();
  });

  await test.step('kayıt olunur', async () => {
    await button(page, /Kayıt ol$/).click();
    await expect(page.getByText('Hesap oluştur')).toBeVisible();
    await fill(page, 'Ad', user.ad);
    await fill(page, 'E-posta', user.eposta);
    await fill(page, 'Şifre', user.sifre);
    await shot('kayit-formu');
    await button(page, 'Kayıt Ol').click();
    await expect(page.getByText(`Merhaba, ${user.ad}`)).toBeVisible();
    await expect(button(page, 'Alanları Keşfet')).toBeVisible();
    await shot('ana-sayfa-yeni');
  });

  await test.step('Keşfet’ten Android seçilir', async () => {
    await page.getByRole('button', { name: 'Keşfet', exact: true }).click();
    await expect(
      page.getByRole('textbox', { name: 'Alan veya terim ara...' }),
    ).toBeVisible();
    await shot('kesfet');
    await button(page, /Android Geliştirme/).click();
    await expect(button(page, 'Bu Yolu Seç')).toBeEnabled();
    await shot('alan-detayi');
  });

  await test.step('seviye, hedef ve süre kaydedilir', async () => {
    await button(page, 'Bu Yolu Seç').click();
    await expect(button(page, 'Kaydet')).toBeDisabled();
    for (const choice of ['Başlangıç', 'İş bulmak', '5 saat']) {
      await page.getByRole('checkbox', { name: choice }).click();
    }
    await expect(button(page, 'Kaydet')).toBeEnabled();
    await shot('tercihler');
    await button(page, 'Kaydet').click();
  });

  let before = 0;
  await test.step('ana sayfada mavi kart görünür', async () => {
    await expect(continueCard(page)).toBeVisible();
    await expect(continueCard(page)).toHaveAccessibleName(
      /Android Geliştirme Yol Haritası.*0 \/ \d+ konu tamamlandı/,
    );
    before = await percent(continueCard(page));
    expect(before).toBe(0);
    await shot('ana-sayfa-mavi-kart');
  });

  await test.step('devam edilir ve konu tamamlanır', async () => {
    await button(page, 'Kaldığın Yerden Devam Et').click();
    const complete = button(page, 'Tamamlandı Olarak İşaretle');
    await expect(complete).toBeVisible();
    await shot('konu-detayi');

    // Sayfanın sonuna kaydır: geçiş butonları tam görünmeli.
    const next = button(page, 'Sonraki');
    await page.mouse.move(210, 400);
    await page.mouse.wheel(0, 20_000);
    await page.waitForTimeout(700);
    const fullHeight = (await next.boundingBox())!.height;
    await shot('konu-sonu');

    await complete.click();
    await expect(button(page, 'Tamamlandı ✓')).toBeVisible();
    // Alt bar büyüyünce "Sonraki" kesilmemeli.
    await page.waitForTimeout(700);
    expect((await next.boundingBox())!.height).toBe(fullHeight);
    await shot('konu-tamamlandi');
  });

  await test.step('yüzde artar', async () => {
    await button(page, /^Geri(?! Al)/).click();
    await expect(button(page, 'PDF indir')).toBeVisible();
    await shot('yol-haritasi');
    await button(page, /^Geri(?! Al)/).click();
    await expect(continueCard(page)).toHaveAccessibleName(
      /1 \/ \d+ konu tamamlandı/,
    );
    expect(await percent(continueCard(page))).toBeGreaterThan(before);
    await shot('ana-sayfa-yuzde-artti');
  });

  expect(errors, 'Sayfada yakalanmayan hata').toEqual([]);
});
