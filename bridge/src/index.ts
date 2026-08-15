/** Cordis plugin that hosts the dedicated DeepSeek Harness mobile gateway. */
import { createServer, type Server } from 'node:http'
import type { Context } from '@deepseek-ai/cordis'
import Schema from '@deepseek-ai/schemastery'
import { handleRequest } from './http.ts'

/** Stable Cordis plugin name. */
export const name = 'dsh-ios-companion-bridge'

/** Network settings for the dedicated mobile gateway. */
export interface Config {
  host: '127.0.0.1' | '0.0.0.0'
  port: number
}

/** Validates deployment-specific Bridge network settings at plugin load. */
export const Config: Schema<Config> = Schema.object({
  host: Schema.union(['127.0.0.1', '0.0.0.0']).default('127.0.0.1'),
  port: Schema.number().min(1).max(65535).default(3090),
})

/** Starts an HTTP server and resolves only after the listener is ready. */
function listen(server: Server, config: Config): Promise<void> {
  return new Promise((resolve, reject) => {
    const onError = (error: Error): void => reject(error)
    server.once('error', onError)
    server.listen(config.port, config.host, () => {
      server.off('error', onError)
      resolve()
    })
  })
}

/** Stops the Bridge listener and waits for its socket to close. */
function close(server: Server): Promise<void> {
  return new Promise((resolve, reject) => {
    server.close((error) => error === undefined ? resolve() : reject(error))
  })
}

/** Mounts the mobile listener for exactly the lifetime of this plugin fiber. */
export async function apply(ctx: Context, config: Config): Promise<void> {
  await ctx.effect(async () => {
    const server = createServer((req, res) => {
      try {
        handleRequest(req, res)
      } catch (error) {
        ctx.logger.warn(error instanceof Error ? error : new Error(String(error)))
        if (!res.headersSent) res.writeHead(400)
        res.end()
      }
    })
    await listen(server, config)
    ctx.logger.info(`iOS companion bridge listening on http://${config.host}:${String(config.port)}`)
    return () => close(server)
  }, 'dsh-ios-companion: HTTP listener')
}
