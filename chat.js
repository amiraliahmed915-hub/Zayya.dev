// Vercel serverless endpoint for ZAYYA AI. Keep GEMINI_API_KEY in Vercel Environment Variables.
export default async function handler(req, res) {
  if (req.method !== 'POST') {
    res.setHeader('Allow', 'POST');
    return res.status(405).json({ error: 'Use POST to send a chat message.' });
  }

  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) {
    return res.status(503).json({
      error: 'GEMINI_API_KEY is missing in Vercel. Add it under Project Settings > Environment Variables, then redeploy.'
    });
  }

  try {
    const body = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const messages = Array.isArray(body.messages) ? body.messages.slice(-12) : [];
    const systemInstruction = typeof body.systemInstruction === 'string'
      ? body.systemInstruction.slice(0, 5000)
      : 'You are ZAYYA AI, a helpful customer support assistant for ZAYYA DEV.';

    const contents = messages
      .filter(m => m && (m.role === 'user' || m.role === 'model') && typeof m.text === 'string')
      .map(m => ({ role: m.role, parts: [{ text: m.text.slice(0, 2000) }] }));

    if (!contents.length) return res.status(400).json({ error: 'Please type a message first.' });

    const upstream = await fetch(
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', 'x-goog-api-key': apiKey },
        body: JSON.stringify({
          systemInstruction: { parts: [{ text: systemInstruction }] },
          contents,
          generationConfig: { maxOutputTokens: 600, temperature: 0.65 }
        })
      }
    );

    const data = await upstream.json().catch(() => ({}));
    if (!upstream.ok) {
      const message = data?.error?.message || `Gemini service returned HTTP ${upstream.status}.`;
      return res.status(502).json({ error: message });
    }

    const reply = data?.candidates?.[0]?.content?.parts?.map(p => p.text || '').join('').trim();
    if (!reply) return res.status(502).json({ error: 'Gemini returned no text. Please try again.' });
    return res.status(200).json({ reply });
  } catch (error) {
    console.error('ZAYYA AI endpoint error:', error);
    return res.status(500).json({ error: 'The chat server could not process this message. Please try again.' });
  }
}
