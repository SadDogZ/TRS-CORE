import { loadEnvFile } from 'node:process';

loadEnvFile(new URL('../.env', import.meta.url));

async function start() {
  const { config } = await import('./core/config.js');
  const { logger } = await import('./core/logger.js');
  const { createApp } = await import('./app.js');
  const { modules } = await import('./modules/index.js');
  const { prisma } = await import('./core/db.js');

  const port = Number(process.env.PORT || config.port);

  const server = createApp().listen(port, () => {
    logger.info(`TRS CORE запущен через Passenger на порту ${port}`);

    for (const module of modules) {
      module.startJobs?.();
    }
  });

  async function shutdown() {
    server.close();
    server.closeAllConnections();
    await prisma.$disconnect().catch(() => {});
    process.exit(0);
  }

  process.on('SIGINT', shutdown);
  process.on('SIGTERM', shutdown);
}

start().catch((error) => {
  console.error('Ошибка запуска TRS CORE:', error);
  process.exit(1);
});