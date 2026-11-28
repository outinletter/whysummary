// WhySummary API 프록시: DeepSeek 키는 Cloudflare 시크릿 DEEPSEEK_API_KEY 에만 둔다.
const MODEL = "deepseek-flash";
const MAX_CHARS = 30000;

const SYSTEM = `너는 글을 요약하는 방법과 글의 구성 논리를 가르치는 편집자다.
사용자가 [번호]가 붙은 문단으로 나눈 글을 주면, 어떻게 요약했는지와 왜 그렇게 했는지를 설명한다.
반드시 아래 형식의 JSON 객체 하나만 출력한다. 코드블록 표시나 다른 설명은 쓰지 않는다.
{
  "genre": "news | story | novel | opinion | other",
  "genre_reason": "장르를 그렇게 판단한 근거 1~2문장",
  "one_line": "글 전체를 한 문장으로 줄인 것",
  "logic_steps": [{"title": "단계 이름", "detail": "이 글에서 그 단계를 어떻게 적용했는지 2~4문장"}],
  "keywords": [{"text": "원문에 글자 그대로 있는 표현", "category": "core | novelty | number | scene | order | impact", "reason": "요약에 남긴 이유 한 문장"}],
  "paragraphs": [{"index": 1, "role": "이 문단의 역할 이름", "purpose": "글쓴이가 이 문단을 이 자리에 둔 이유", "kept": true, "keep_reason": "요약에 남기거나 덜어낸 이유"}],
  "summary": "3~5문장 요약",
  "script": "1~2분 분량의 유튜브 소개 대본. 첫 문장은 시청자를 붙잡는 장면이나 질문으로, 말하듯 짧은 문장으로"
}
규칙:
- 장르마다 기준을 다르게 쓴다. 뉴스는 사실(역피라미드, 숫자·최초·파장), 이야기는 인과(시작-사건-결말), 소설은 변화(갈등-위기-절정-해소, 인물의 선택과 전환점), 논설은 논리(주장-근거-반론-결론).
- logic_steps는 4~6개로, 한 문장 요약 → 문단 역할 분류 → 남길 것과 버릴 것의 기준 → 다시 배열한 순서 → 마무리 방식의 흐름을 따른다.
- keywords의 text는 원문에 글자 그대로 나오는 2~15자 표현만 쓴다. 10~25개.
- category: core=핵심 사실·고유명사, novelty=최초·유일·이례적 표현, number=숫자, scene=눈에 그려지는 장면, order=순서·절차, impact=결과·파장. 소설·이야기에서는 scene과 order와 impact를 중심으로 쓴다.
- paragraphs는 입력의 [번호] 문단마다 하나씩, 번호를 그대로 쓴다. 메뉴 문구나 사진 설명처럼 본문이 아닌 줄은 role을 "본문 외"로 하고 kept는 false로 한다.
- 모든 설명은 한국어로 쓴다. 원문이 다른 언어면 keywords의 text만 원문 그대로 쓴다.`;

function json(obj, status = 200) {
  return new Response(JSON.stringify(obj), {
    status,
    headers: { "content-type": "application/json; charset=utf-8" },
  });
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (request.method === "GET" && url.pathname === "/") return json({ ok: true });
    if (request.method !== "POST" || url.pathname !== "/analyze") return json({ error: "not found" }, 404);
    if (!env.DEEPSEEK_API_KEY) return json({ error: "server key missing" }, 500);

    let paragraphs;
    try {
      ({ paragraphs } = await request.json());
    } catch {
      return json({ error: "bad request" }, 400);
    }
    if (!Array.isArray(paragraphs) || paragraphs.length === 0) return json({ error: "empty" }, 400);
    paragraphs = paragraphs.map(String);
    if (paragraphs.join("").length > MAX_CHARS) return json({ error: "too long" }, 413);

    const numbered = paragraphs.map((p, i) => `[${i + 1}] ${p}`).join("\n\n");
    const upstream = await fetch("https://api.deepseek.com/chat/completions", {
      method: "POST",
      headers: {
        "content-type": "application/json",
        authorization: `Bearer ${env.DEEPSEEK_API_KEY}`,
      },
      body: JSON.stringify({
        model: MODEL,
        max_tokens: 32000,
        thinking: { type: "disabled" },
        stream: true,
        response_format: { type: "json_object" },
        messages: [
          { role: "system", content: SYSTEM },
          { role: "user", content: "다음 글을 분석해서 JSON으로 답해줘.\n\n" + numbered },
        ],
      }),
    });
    if (!upstream.ok) {
      return json({ error: `upstream ${upstream.status}`, detail: (await upstream.text()).slice(0, 300) }, 502);
    }
    // SSE에서 content 조각만 뽑아 그대로 흘려보낸다(연결이 놀지 않게).
    const { readable, writable } = new TransformStream();
    const writer = writable.getWriter();
    const enc = new TextEncoder();
    const pump = (async () => {
      const reader = upstream.body.getReader();
      const dec = new TextDecoder();
      let buf = "";
      try {
        while (true) {
          const { done, value } = await reader.read();
          if (done) break;
          buf += dec.decode(value, { stream: true });
          let i;
          while ((i = buf.indexOf("\n")) >= 0) {
            const line = buf.slice(0, i).trim();
            buf = buf.slice(i + 1);
            if (!line.startsWith("data:")) continue;
            const payload = line.slice(5).trim();
            if (payload === "[DONE]") continue;
            try {
              const delta = JSON.parse(payload)?.choices?.[0]?.delta?.content;
              if (delta) await writer.write(enc.encode(delta));
            } catch {}
          }
        }
      } finally {
        await writer.close();
      }
    })();
    ctx.waitUntil(pump);
    return new Response(readable, { headers: { "content-type": "text/plain; charset=utf-8" } });
  },
};
