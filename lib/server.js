// server.js
const express = require('express');
const axios = require('axios');
const cors = require('cors');
const app = express();
app.use(cors());
app.use(express.json());

const CLIENT_ID = 'TU_CLIENT_ID';
const SECRET = 'TU_SECRET';

app.post('/create-order', async (req, res) => {
  const { cart, total } = req.body;

  const auth = Buffer.from(`${CLIENT_ID}:${SECRET}`).toString('base64');
  const tokenRes = await axios.post('https://api-m.sandbox.paypal.com/v1/oauth2/token',
    'grant_type=client_credentials',
    { headers: { Authorization: `Basic ${auth}`, 'Content-Type': 'application/x-www-form-urlencoded' } });

  const accessToken = tokenRes.data.access_token;

  const orderRes = await axios.post('https://api-m.sandbox.paypal.com/v2/checkout/orders', {
    intent: 'CAPTURE',
    purchase_units: [{
      amount: {
        currency_code: 'USD',
        value: total.toFixed(2),
      }
    }]
  }, {
    headers: { Authorization: `Bearer ${accessToken}`, 'Content-Type': 'application/json' }
  });

  const approvalUrl = orderRes.data.links.find(link => link.rel === 'approve').href;
  res.json({ approvalUrl });
});

app.listen(3000, () => console.log('Servidor PayPal corriendo en puerto 3000'));
