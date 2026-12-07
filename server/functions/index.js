// Optional daily FCM campaign. Stateless: it fetches public prices and publishes to FCM topics.
// It never receives, stores or logs anything about users.
// If you deploy this, build the app with --dart-define=LOCAL_DAILY=false so users do not get two
// daily notifications (one local, one pushed).
//
//   cd server/functions && npm install
//   firebase functions:secrets:set GOLD_API_KEY
//   firebase deploy --only functions
const { onSchedule } = require('firebase-functions/v2/scheduler');
const { defineSecret } = require('firebase-functions/params');
const admin = require('firebase-admin');
admin.initializeApp();

const GOLD_API_KEY = defineSecret('GOLD_API_KEY');
const CODES = ['USD', 'EUR', 'GBP', 'PKR'];

const TEXT = {
  en: { ratesTitle: "💱 Today's Exchange Rates", goldTitle: "🥇 Today's Gold Price", footer: 'Open Mizan for more.' },
  fa: { ratesTitle: '💱 نرخ ارز امروز', goldTitle: '🥇 قیمت طلای امروز', footer: 'برای اطلاعات بیشتر میزان را باز کنید.' },
  ps: { ratesTitle: '💱 د نن ورځې د اسعارو نرخ', goldTitle: '🥇 د نن ورځې د سرو زرو بیه', footer: 'د نورو معلوماتو لپاره میزان پرانیزئ.' },
};

const fmt = (n) => new Intl.NumberFormat('en', { maximumFractionDigits: 2 }).format(n);

async function rates() {
  const r = await fetch(`https://api.frankfurter.dev/v2/rates?base=AFN&quotes=${CODES.join(',')}`);
  if (!r.ok) throw new Error(`frankfurter ${r.status}`);
  return r.json(); // [{date, base, quote, rate}]
}

async function gold24AfnPerGram(afnToUsd) {
  const r = await fetch('https://goldapi.dev/api/v1/karat?currency=USD', {
    headers: { 'X-API-Key': GOLD_API_KEY.value(), Accept: 'application/json' },
  });
  if (!r.ok) throw new Error(`goldapi ${r.status}`);
  const j = await r.json();
  const usd = j.karats.find((k) => k.karat === 24).gram;
  return usd / afnToUsd; // USD per gram -> AFN per gram
}

function send(topic, title, body, route) {
  return admin.messaging().send({
    topic,
    notification: { title, body },
    data: { route },
    android: { notification: { channelId: 'daily_prices' } },
    apns: { payload: { aps: { sound: 'default' } } },
  });
}

exports.dailyPrices = onSchedule(
  { schedule: '0 9 * * *', timeZone: 'Asia/Kabul', secrets: [GOLD_API_KEY] },
  async () => {
    const rows = await rates();
    const lines = rows.map((r) => `1 ${r.quote} = ${fmt(1 / r.rate)} AFN`);
    const usd = rows.find((r) => r.quote === 'USD');

    let goldLines = null;
    try {
      const g24 = await gold24AfnPerGram(usd.rate);
      goldLines = [22, 21].map((k) => `${k}K: ${fmt((g24 * k) / 24)} AFN/g`);
    } catch (e) {
      console.error('gold price unavailable', e.message);
    }

    for (const lang of Object.keys(TEXT)) {
      const t = TEXT[lang];
      await send(`rates_${lang}`, t.ratesTitle, [...lines, t.footer].join('\n'), '/exchange');
      if (goldLines) await send(`gold_${lang}`, t.goldTitle, [...goldLines, t.footer].join('\n'), '/gold');
    }
  }
);
