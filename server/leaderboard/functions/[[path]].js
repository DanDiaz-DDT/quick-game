// Cloudflare Pages sends every request here.
import service from "../src/index.js";

export const onRequest = ({ request, env }) => service.fetch(request, env);
