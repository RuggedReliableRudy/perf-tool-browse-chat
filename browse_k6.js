import http from 'k6/http';
import { check, sleep } from 'k6';

export const options = {
  stages: [
    { duration: '30s', target: 10 },
    { duration: '2m30s', target: 10 },
    { duration: '30s', target: 0 },
  ],
  thresholds: {
    http_req_duration: ['p(95)<800'],
    http_req_failed:   ['rate<0.05'],
  },
};

const PAGES = [
  { url: 'https://www.gatling.io/',        name: 'home' },
  { url: 'https://www.gatling.io/platform',name: 'platform' },
  { url: 'https://docs.gatling.io/',       name: 'docs' },
  { url: 'https://community.gatling.io/',  name: 'community' },
];

export default function () {
  for (const p of PAGES) {
    const res = http.get(p.url, {
      headers: {
        'User-Agent': 'k6-browse/1.0',
        'Cache-Control': 'no-cache',
        'Pragma': 'no-cache',
      },
      redirects: 5,
    });
    check(res, {
      [`${p.name} status ok`]: (r) => [200,201,202,203,204,301,302,303,307,308,304].includes(r.status),
    });
    sleep(1);
  }
}
