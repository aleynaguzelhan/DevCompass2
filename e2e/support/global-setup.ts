import { checkBackend } from '../scripts/check-backend.js';

export default async function globalSetup() {
  await checkBackend();
}
