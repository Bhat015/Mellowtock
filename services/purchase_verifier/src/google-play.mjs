import { GoogleAuth } from 'google-auth-library';
import { PACKAGE, PRODUCT } from './core.mjs';

const BASE = 'https://androidpublisher.googleapis.com/androidpublisher/v3/applications';

export class PlayError extends Error {
  constructor(kind) { super(kind); this.name = 'PlayError'; this.kind = kind; }
}

export class GooglePlay {
  constructor(auth = new GoogleAuth({ scopes: ['https://www.googleapis.com/auth/androidpublisher'] })) {
    this.auth = auth;
  }

  async request(method, path) {
    try {
      const client = await this.auth.getClient();
      const response = await client.request({
        url: `${BASE}/${PACKAGE}/${path}`, method,
        ...(method === 'POST' ? { data: {} } : {}),
        timeout: 2500, retry: false,
        maxRedirects: 0,
      });
      return response.data;
    } catch (error) {
      // Never propagate Gaxios errors: request URLs contain purchase tokens.
      const code = error?.response?.status;
      throw new PlayError([400, 404, 410].includes(code) ? 'invalid_token' : 'unavailable');
    }
  }

  get(token) {
    return this.request('GET', `purchases/productsv2/tokens/${encodeURIComponent(token)}`);
  }

  acknowledge(token) {
    return this.request('POST', `purchases/products/${PRODUCT}/tokens/${encodeURIComponent(token)}:acknowledge`);
  }
}
