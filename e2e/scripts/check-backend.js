// Backend kapalıysa testler başlamadan anlaşılır bir hata verilir.
import { pathToFileURL } from 'node:url';

export const backendUrl = process.env.API_BASE_URL ?? 'http://localhost:8081';

export async function checkBackend() {
  let problem;
  try {
    const response = await fetch(`${backendUrl}/api/areas`, {
      signal: AbortSignal.timeout(5000),
    });
    if (!response.ok) problem = `/api/areas ${response.status} döndürdü`;
  } catch (error) {
    problem = error.cause?.code ?? error.message;
  }
  if (problem) {
    throw new Error(
      `Backend'e ulaşılamıyor: ${backendUrl} (${problem}).\n` +
        'DevCompass klasöründe `./mvnw spring-boot:run` ile başlatıp ' +
        '8081 portunda çalıştığını kontrol edin.',
    );
  }
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  try {
    await checkBackend();
  } catch (error) {
    console.error(error.message);
    process.exit(1);
  }
}
