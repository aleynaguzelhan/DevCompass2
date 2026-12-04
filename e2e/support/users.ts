import { randomUUID } from 'node:crypto';

/** Her test için benzersiz, gerçek olmayan bir hesap. */
export function randomUser() {
  const id = randomUUID().slice(0, 12);
  return {
    ad: 'E2E Test',
    eposta: `e2e-${id}@example.com`,
    sifre: `Sifre-${id}`,
  };
}
