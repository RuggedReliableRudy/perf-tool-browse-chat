import { htmlReport } from "https://raw.githubusercontent.com/benc-uk/k6-reporter/main/dist/bundle.js";
import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  scenarios: {
    browse: {
      executor: 'ramping-vus',
      startVUs: 0,
      stages: [
        { duration: '60s', target: 10 },
        { duration: '120s', target: 10 },
        { duration: '30s', target: 0 },
      ],
    },
  },
  thresholds: {
    http_req_failed: ['rate<0.01'],
    http_req_duration: ['p(95)<800'],
  },
};

const BASE = 'https://gatling.io';
const HEADERS = {
  'Cache-Control': 'no-cache',
  'Pragma': 'no-cache',
  'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
  'Accept-Encoding': 'gzip, deflate, br',
  'User-Agent': 'k6',
};

function ts() { return Date.now(); }

function page(path, name) {
  const url = `${BASE}${path}${path.includes('?') ? '&' : '?'}v=${ts()}`;
  const res = http.get(url, { headers: HEADERS });
  check(res, { [`${name} 200`]: (r) => r.status === 200 });
  sleep(Math.random() * 2 + 1);
}

export default function () {
  page('/', 'home');
  page('/docs/', 'docs');
  page('/products', 'products');
  page('/community/', 'community');
}
export function handleSummary(data) {
  // k6 will write this file into the current working directory
  return {
    "k6-report.html": htmlReport(data),
  };
}