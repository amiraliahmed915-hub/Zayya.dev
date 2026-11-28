// Vercel serverless function: keeps the Gemini API key on the server.
export default async function handler(req, res) {
  if (req.method !== 'POST') {
    res.setHeader('Allow', 'POST');
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const apiKey = process.env.GEMINI_API_KEY;
  if (!apiKey) return res.status(500).json({ error: 'Chat AI is not configured yet.' });

  try {
    const body = typeof req.body === 'string' ? JSON.parse(req.body) : (req.body || {});
    const messages = Array.isArray(body.messages) ? body.messages.slice(-12) : [];
    const systemInstruction = typeof body.systemInstruction === 'string'
      ? body.systemInstruction.slice(0, 5000)
      : 'You are ZAYYA DEV customer support. Answer briefly and helpfully.';

    const contents = messages
      .filter(m => m && (m.role === 'user' || m.role === 'model') && typeof m.text === 'string')
      .map(m => ({ role: m.role, parts: [{ text: m.text.slice(0, 1500) }] }));

    if (!contents.length) return res.status(400).json({ error: 'Please enter a message.' });

    const response = await fetch('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json', 'x-goog-api-key': apiKey },
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: systemInstruction }] },
        contents,
        generationConfig: { maxOutputTokens: 400, temperature: 0.7 }
      })
    });

    const data = await response.json();
    if (!response.ok) {
      return res.status(502).json({ error: data?.error?.message || 'Gemini request failed.' });
    }
    const reply = data?.candidates?.[0]?.content?.parts?.map(p => p.text || '').join('').trim();
    if (!reply) return res.status(502).json({ error: 'Gemini returned an empty response.' });
    return res.status(200).json({ reply });
  } catch (error) {
    return res.status(500).json({ error: 'Unable to process chat request.' });
  }
}
