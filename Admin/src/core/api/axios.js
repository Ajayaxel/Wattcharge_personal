import axios from 'axios';
import { setupInterceptors } from './interceptor';

const API_BASE_URL = 'http://localhost:5001/api/v1';

const api = axios.create({
  baseURL: API_BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Attach the authorization and error interceptors
setupInterceptors(api);

export default api;
