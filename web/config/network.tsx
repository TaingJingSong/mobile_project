import * as Keychain from 'react-native-keychain';

export const BASE_URL = '';
// export const BASE_URL = 'https://sds-dev-api.innotechcambodia.com/api/v1/'; //dev-server
// export const BASE_URL = 'https://dse-uat-api.innotechsolution.tech/api/v1/'; //uat-server
// export const BASE_URL = Platform.OS === 'ios' ? 'http://localhost:8000/api/v1/' : 'http://192.168.0.229:8000/api/v1/';
// export const BASE_URL = "http://192.168.0.172:8800/api/v1/";
// export const BASE_URL = 'http://192.168.0.107:8001/api/v1/';
// export const BASE_URL = "http://192.168.0.113:8800/api/v1/";


const TIMEOUT = 60000;

const getToken = async (): Promise<string | null> => {
  try {
    const credentials = await Keychain.getGenericPassword();
    return credentials ? credentials.password : null;
  } catch (error) {
    console.error('Error retrieving token:', error);
    return null;
  }
};

type HTTPMethod = 'GET' | 'POST' | 'PUT' | 'DELETE';

interface RequestType {
  endpoint: string;
  method?: HTTPMethod;
  body?: object;
  accessToken?: string;
  isDebug?: boolean;
  onError?: (err: any) => void;
}

type ApiResponse<T = any> = {
  ok: boolean;
  status: number;
  message: string;
  data: T | null;
  raw?: any;
};

const request = async ({
  method = 'GET',
  endpoint,
  body,
  accessToken,
  isDebug = true,
  onError,
}: RequestType): Promise<ApiResponse> => {
  const controller = new AbortController();
  const timeoutId = setTimeout(() => controller.abort(), TIMEOUT);
  const RT = (global as any).Reactotron;

  try {
    const token = accessToken ?? (await getToken());
    const isFormData = body instanceof FormData;

    const headers: HeadersInit_ = {
      Accept: 'application/json',
      'Cache-Control': 'no-cache',
      ...(token && { Authorization: `Bearer ${token}` }),
      ...(!isFormData && { 'Content-Type': 'application/json' }),
    };

    // ─── Debug request BEFORE fetch ───────────────
    if (isDebug) {
      console.log('API REQUEST', {
        method,
        url: `${BASE_URL}${endpoint}`,
        headers,
        body: isFormData ? '<FormData>' : body,
      });
    }

    RT?.display?.({
      name: 'API REQUEST',
      preview: `${method} ${endpoint}`,
      value: { headers, body: isFormData ? '<FormData>' : body },
    });

    const response = await fetch(`${BASE_URL}${endpoint}`, {
      method,
      headers,
      signal: controller.signal,
      ...(body && { body: isFormData ? body : JSON.stringify(body) }),
    });

    // ─── Parse response safely ────────────────────
    let parsed: any = null;
    try {
      const text = await response.text();
      parsed = text ? JSON.parse(text) : null;
    } catch {
      parsed = null;
    }


    RT?.display?.({
      name: 'API RESPONSE',
      preview: `${response.status} ${endpoint}`,
      value: parsed,
    });

    if (isDebug) {
      console.log('API RESPONSE', {
        status: response.status,
        endpoint,
        data: parsed,
      });
    }


    // ─── Status handling ──────────────────────────
    switch (response.status) {
      case 200:
      case 201:
        return {
          ok: true,
          status: response.status,
          message: parsed?.message ?? 'Success',
          data: parsed,
        };

      case 204:
        return {
          ok: true,
          status: 204,
          message: 'No content',
          data: null,
        };

      case 400:
        return handleError(response, parsed, 'Bad request', onError);

      case 401:
        return handleError(response, parsed, 'Unauthorized', onError);

      case 403:
        return handleError(response, parsed, 'Forbidden', onError);

      case 404:
        return handleError(response, parsed, 'Not found', onError);

      case 422:
        return handleError(response, parsed, 'Validation error', onError);

      default:
        return handleError(response, parsed, 'Server error', onError);
    }
  } catch (error: any) {
    const isTimeout = error?.name === 'AbortError';

    const errorData: ApiResponse = {
      ok: false,
      status: isTimeout ? 408 : 500,
      message: isTimeout ? 'Request timeout' : 'Network error',
      data: null,
      raw: error,
    };

    onError?.(errorData);
    return errorData;
  } finally {
    clearTimeout(timeoutId);
  }
};

const handleError = (
  response: Response,
  parsed: any,
  fallbackMessage: string,
  onError?: (err: any) => void
): ApiResponse => {
  const errorData: ApiResponse = {
    ok: false,
    status: response.status,
    message: parsed?.message || fallbackMessage,
    data: parsed ?? null,
  };

  onError?.(errorData);
  return errorData;
};


const api = {
  get: (endpoint: string, body?: object, onError?: (err: any) => void) =>
    request({ method: 'GET', endpoint, body, onError }),
  post: (endpoint: string, body?: object, onError?: (err: any) => void) =>
    request({ method: 'POST', endpoint, body, onError }),
  put: (endpoint: string, body: object, onError?: (err: any) => void) =>
    request({ method: 'PUT', endpoint, body, onError }),
  delete: (endpoint: string, onError?: (err: any) => void) =>
    request({ method: 'DELETE', endpoint, onError }),
};