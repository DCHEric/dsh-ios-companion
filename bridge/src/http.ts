/** HTTP request handling for the first version of the mobile Bridge protocol. */
import type { IncomingMessage, ServerResponse } from 'node:http'
import { createHealthResponse } from './protocol.ts'

/** Writes one JSON response with explicit cache and content-type headers. */
function sendJson(res: ServerResponse, status: number, value: unknown): void {
  const body = JSON.stringify(value)
  res.writeHead(status, {
    'cache-control': 'no-store',
    'content-length': Buffer.byteLength(body),
    'content-type': 'application/json; charset=utf-8',
  })
  res.end(body)
}

/** Dispatches the public Bridge HTTP endpoints. */
export function handleRequest(req: IncomingMessage, res: ServerResponse): void {
  const url = new URL(req.url ?? '/', 'http://bridge.local')
  if (req.method === 'GET' && url.pathname === '/v1/health') {
    sendJson(res, 200, createHealthResponse())
    return
  }
  sendJson(res, 404, { error: 'not_found' })
}
