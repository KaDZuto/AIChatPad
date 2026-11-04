import os
#!/usr/bin/env python3
import http.server
import json
import re
import subprocess
import base64
import time
import urllib.request
import urllib.error
import logging
import socketserver

logging.basicConfig(level=logging.INFO, format='%(asctime)s [%(levelname)s] %(message)s')

DEFAULT_GEMINI_KEY = os.environ.get('GEMINI_API_KEY', '')
DEFAULT_OPENROUTER_KEY = os.environ.get('OPENROUTER_API_KEY', '')

def get_openrouter_key_info(api_key):
    try:
        req = urllib.request.Request(
            'https://openrouter.ai/api/v1/auth/key',
            headers={'Authorization': f'Bearer {api_key}'}
        )
        with urllib.request.urlopen(req, timeout=10) as r:
            return json.loads(r.read())
    except Exception as e:
        return {'error': str(e)}

def get_openrouter_models():
    try:
        req = urllib.request.Request('https://openrouter.ai/api/v1/models')
        with urllib.request.urlopen(req, timeout=10) as r:
            res = json.loads(r.read())
            models = []
            for item in res.get('data', []):
                mid = item.get('id', '')
                pricing = item.get('pricing', {})
                prompt_cost = str(pricing.get('prompt', ''))
                # Only include FREE models as required
                if mid.endswith(':free'):
                    models.append({
                        'id': mid,
                        'name': item.get('name', mid),
                        'context_length': item.get('context_length'),
                        'pricing': pricing,
                        'provider': 'openrouter',
                        'description': item.get('description', '')[:200]
                    })
            return models
    except Exception as e:
        logging.error(f'OpenRouter models fetch error: {e}')
        return []

def get_gemini_models(api_key):
    try:
        url = f'https://generativelanguage.googleapis.com/v1beta/models?key={api_key}'
        req = urllib.request.Request(url)
        with urllib.request.urlopen(req, timeout=10) as r:
            res = json.loads(r.read())
            models = []
            for m in res.get('models', []):
                methods = m.get('supportedGenerationMethods', [])
                if 'generateContent' in methods:
                    raw_name = m.get('name', '')
                    clean_id = raw_name.replace('models/', '')
                    if any(bad in clean_id for bad in ['1.5', '2.0', 'robotics', 'computer-use', 'banana', 'lyria', 'customtools', 'transcribe']):
                        continue
                    models.append({
                        'id': clean_id,
                        'name': m.get('displayName', clean_id),
                        'context_length': m.get('inputTokenLimit', 1048576),
                        'output_token_limit': m.get('outputTokenLimit', 8192),
                        'provider': 'gemini',
                        'description': m.get('description', '')
                    })
            models.sort(key=lambda x: (0 if x['id'] == 'gemini-3.5-flash-lite' else (1 if 'flash-lite' in x['id'] else 2)))
            return models
    except Exception as e:
        logging.error(f'Gemini models fetch error: {e}')
        return []

def handle_chat_gemini(api_key, model, messages, web_search=False):
    clean_model = model.replace('models/', '')
    if not clean_model or clean_model in ['gemini-flash-latest', 'gemini-2.0-flash', 'gemini-1.5-flash']:
        clean_model = 'gemini-3.5-flash-lite'
    try:
        return _do_chat_gemini(api_key, clean_model, messages, web_search)
    except Exception as e:
        logging.warning(f"Gemini error with model {clean_model}: {e}. Retrying with gemini-3.5-flash-lite fallback...")
        if clean_model != 'gemini-3.5-flash-lite':
            return _do_chat_gemini(api_key, 'gemini-3.5-flash-lite', messages, web_search)
        raise

def _do_chat_gemini(api_key, clean_model, messages, web_search=False):
    url = f'https://generativelanguage.googleapis.com/v1beta/models/{clean_model}:generateContent?key={api_key}'
    
    contents = []
    system_instruction = None

    for m in messages:
        role = m.get('role', 'user')
        parts_input = m.get('parts', [])
        content_parts = []
        
        for part in parts_input:
            if isinstance(part, str):
                content_parts.append({'text': part})
            elif isinstance(part, dict):
                if 'text' in part:
                    content_parts.append({'text': part['text']})
                elif 'image_base64' in part:
                    mime = part.get('mime_type', 'image/jpeg')
                    content_parts.append({
                        'inline_data': {
                            'mime_type': mime,
                            'data': part['image_base64']
                        }
                    })
                elif 'audio_base64' in part:
                    mime = part.get('mime_type', 'audio/wav')
                    content_parts.append({
                        'inline_data': {
                            'mime_type': mime,
                            'data': part['audio_base64']
                        }
                    })
        
        if role == 'system':
            system_instruction = {'parts': content_parts}
        else:
            gemini_role = 'model' if role == 'assistant' else 'user'
            contents.append({
                'role': gemini_role,
                'parts': content_parts
            })
            
    payload = {
        'contents': contents,
        'generationConfig': {
            'temperature': 0.7,
            'maxOutputTokens': 4096
        }
    }
    if system_instruction:
        payload['systemInstruction'] = system_instruction
        
    if web_search:
        payload['tools'] = [{'googleSearch': {}}]
        
    data_bytes = json.dumps(payload).encode('utf-8')
    req = urllib.request.Request(
        url,
        data=data_bytes,
        headers={'Content-Type': 'application/json'}
    )
    
    with urllib.request.urlopen(req, timeout=60) as r:
        res = json.loads(r.read())
        candidate = res.get('candidates', [{}])[0]
        text_parts = []
        for p in candidate.get('content', {}).get('parts', []):
            if 'text' in p:
                text_parts.append(p['text'])
        full_text = '\n'.join(text_parts).strip()
        grounding = candidate.get('groundingMetadata')
        return {
            'reply': full_text,
            'grounding': grounding,
            'finish_reason': candidate.get('finishReason')
        }

def handle_chat_openrouter(api_key, model, messages, web_search=False):
    if not model or 'exp:free' in model or model == 'openrouter/auto':
        model = 'nvidia/nemotron-3.5-lightning:free'
    try:
        return _do_chat_openrouter(api_key, model, messages, web_search)
    except Exception as e:
        logging.warning(f"OpenRouter error with model {model}: {e}. Retrying with nvidia/nemotron-3.5-lightning:free fallback...")
        if model != 'nvidia/nemotron-3.5-lightning:free':
            return _do_chat_openrouter(api_key, 'nvidia/nemotron-3.5-lightning:free', messages, web_search)
        raise

def _do_chat_openrouter(api_key, model, messages, web_search=False):
    url = 'https://openrouter.ai/api/v1/chat/completions'
    
    or_messages = []
    for m in messages:
        role = m.get('role', 'user')
        parts = m.get('parts', [])
        
        content = []
        only_text = True
        for p in parts:
            if isinstance(p, str):
                content.append({'type': 'text', 'text': p})
            elif isinstance(p, dict):
                if 'text' in p:
                    content.append({'type': 'text', 'text': p['text']})
                elif 'image_base64' in p:
                    only_text = False
                    mime = p.get('mime_type', 'image/jpeg')
                    b64 = p['image_base64']
                    content.append({
                        'type': 'image_url',
                        'image_url': {'url': f'data:{mime};base64,{b64}'}
                    })
                elif 'audio_base64' in p:
                    content.append({'type': 'text', 'text': '[Audio Attachment]'})
        
        if only_text and len(content) == 1:
            or_messages.append({'role': role, 'content': content[0]['text']})
        else:
            or_messages.append({'role': role, 'content': content})
            
    payload = {
        'model': model,
        'messages': or_messages
    }
    if web_search:
        payload['plugins'] = [{'id': 'web'}]
        
    data_bytes = json.dumps(payload).encode('utf-8')
    req = urllib.request.Request(
        url,
        data=data_bytes,
        headers={
            'Content-Type': 'application/json',
            'Authorization': f'Bearer {api_key}',
            'HTTP-Referer': 'https://ipad.ai-hub.local',
            'X-Title': 'iPad iOS 10 AI Assistant'
        }
    )
    with urllib.request.urlopen(req, timeout=60) as r:
        res = json.loads(r.read())
        reply = res.get('choices', [{}])[0].get('message', {}).get('content', '')
        return {
            'reply': reply,
            'usage': res.get('usage', {})
        }

def synthesize_gemini_voice(api_key, text):
    try:
        url = f'https://generativelanguage.googleapis.com/v1beta/models/gemini-3.8-flash-lite-tts:generateContent?key={api_key}'
        payload = {
            'contents': [{'parts': [{'text': text[:500]}]}],
            'generationConfig': {
                'responseModalities': ['AUDIO'],
                'speechConfig': {'voiceConfig': {'prebuiltVoiceConfig': {'voiceName': 'Aoede'}}}
            }
        }
        req = urllib.request.Request(url, data=json.dumps(payload).encode('utf-8'), headers={'Content-Type': 'application/json'})
        with urllib.request.urlopen(req, timeout=30) as r:
            res = json.loads(r.read())
            cand = res.get('candidates', [{}])[0].get('content', {}).get('parts', [])[0]
            if 'inlineData' in cand:
                return cand['inlineData']['data']
    except Exception as e:
        logging.error(f'Voice synthesis error: {e}')
    return None


import subprocess

def search_web_images(query, limit=5):
    try:
        url = 'https://yandex.com/images/search?text=' + urllib.parse.quote(query)
        req = urllib.request.Request(url, headers={
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36'
        })
        html = urllib.request.urlopen(req, timeout=6).read().decode('utf-8', errors='ignore')
        imgs = re.findall(r'img_href&quot;:&quot;(https:[^&]+)&quot;', html)
        if not imgs:
            imgs = re.findall(r'"img_href":"(https:[^"]+)"', html)
            
        clean_imgs = []
        for img in imgs:
            if any(img.lower().endswith(ext) or (ext + '?') in img.lower() for ext in ['.jpg', '.jpeg', '.png', '.webp']):
                if img not in clean_imgs:
                    clean_imgs.append(img)
            if len(clean_imgs) >= limit:
                break
        return clean_imgs
    except Exception as e:
        logging.error(f'Image search error for {query}: {e}')
        return []

def extract_image_query(text):
    if not text:
        return None
    patterns = [
        r'(?:покажи|найди|скинь|подбери|выведи|скинь мне)\s+(?:мне\s+)?(?:картинки|фото|изображения|рисунки|фотографии)\s*(?:с|про|из|по)?\s*([^,\.!\?]+)',
        r'(?:картинки|фото|изображения|рисунки)\s+(?:с|про|из|по)?\s*([^,\.!\?]+)',
        r'(?:show|find|get)\s+(?:me\s+)?(?:images|pictures|photos)\s+(?:of)?\s*([^,\.!\?]+)'
    ]
    for p in patterns:
        m = re.search(p, text, re.IGNORECASE)
        if m:
            q = m.group(1).strip()
            q = re.sub(r'\b(пожалуйста|плиз|быстро|сейчас|срочно)\b', '', q, flags=re.IGNORECASE).strip()
            if len(q) > 1:
                return q
    return None

def render_mermaid_to_b64(mermaid_code):
    try:
        clean_code = mermaid_code.strip()
        req = urllib.request.Request('https://kroki.io/mermaid/png',
            data=clean_code.encode('utf-8'),
            headers={'Content-Type': 'text/plain; charset=utf-8', 'User-Agent': 'Mozilla/5.0'}
        )
        img_bytes = urllib.request.urlopen(req, timeout=12).read()
        if len(img_bytes) > 0:
            return base64.b64encode(img_bytes).decode('utf-8')
    except Exception as e:
        logging.error(f'Kroki Mermaid render error: {e}')
    return None

def render_svg_to_b64(svg_code):
    try:
        proc = subprocess.Popen(['rsvg-convert', '-f', 'png'], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        out, err = proc.communicate(input=svg_code.encode('utf-8'), timeout=5)
        if proc.returncode == 0 and len(out) > 0:
            return base64.b64encode(out).decode('utf-8')
    except Exception as e:
        logging.error(f'SVG render error: {e}')
    return None

def enrich_response(res, last_user_text):
    # res is dict with 'reply'
    reply = res.get('reply', '')
    
    # 1. Check for image search intent
    img_q = extract_image_query(last_user_text)
    images = []
    if img_q:
        images = search_web_images(img_q, limit=6)
        
    # Check for direct image URLs in markdown ![alt](url)
    md_imgs = re.findall(r'!\[.*?\]\((https?://[^\s\)]+)\)', reply)
    for u in md_imgs:
        if u not in images:
            images.append(u)
            
    res['gallery'] = images
    
    # 2. Check for Mermaid diagrams ```mermaid ... ```
    mermaid_blocks = re.findall(r'```(?:mermaid)\s*([\s\S]*?)```', reply, re.IGNORECASE)
    rendered_diagrams = []
    for m_code in mermaid_blocks:
        b64_diag = render_mermaid_to_b64(m_code)
        if b64_diag:
            rendered_diagrams.append(b64_diag)
    if rendered_diagrams:
        res['diagrams'] = rendered_diagrams
        
    # 3. Check for SVG blocks <svg ... </svg>
    svg_blocks = re.findall(r'(<svg[\s\S]*?</svg>)', reply, re.IGNORECASE)
    rendered_svgs = []
    for s_code in svg_blocks:
        b64_svg = render_svg_to_b64(s_code)
        if b64_svg:
            rendered_svgs.append(b64_svg)
    if rendered_svgs:
        res['svgs'] = rendered_svgs
        
    return res

class AIProxyHandler(http.server.BaseHTTPRequestHandler):
    def send_cors_headers(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type, Authorization, X-Provider, X-API-Key, X-Gemini-Key, X-OpenRouter-Key')

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_cors_headers()
        self.end_headers()

    def do_GET(self):
        if self.path.startswith("/asuna/") or self.path.startswith("/www/"):
            clean_p = self.path.replace("/asuna/", "/").replace("/www/", "/").split("?")[0]
            if clean_p == "/" or clean_p == "":
                clean_p = "/index.html"
            local_path = "/opt/ai-proxy/www" + clean_p
            if os.path.isfile(local_path):
                self.send_response(200)
                if local_path.endswith(".html"): self.send_header("Content-Type", "text/html; charset=utf-8")
                elif local_path.endswith(".js"): self.send_header("Content-Type", "application/javascript")
                elif local_path.endswith(".json"): self.send_header("Content-Type", "application/json")
                elif local_path.endswith(".png"): self.send_header("Content-Type", "image/png")
                elif local_path.endswith(".moc") or local_path.endswith(".mtn"): self.send_header("Content-Type", "application/octet-stream")
                self.send_cors_headers()
                self.end_headers()
                with open(local_path, "rb") as lf:
                    self.wfile.write(lf.read())
                return
        if self.path == '/health':
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.send_cors_headers()
            self.end_headers()
            self.wfile.write(b'{"status":"ok","service":"ai-proxy-ios10"}')
            return
            
        elif self.path.startswith('/models'):
            gem_key = self.headers.get('X-Gemini-Key', DEFAULT_GEMINI_KEY)
            or_key = self.headers.get('X-OpenRouter-Key', DEFAULT_OPENROUTER_KEY)
            
            gem_models = get_gemini_models(gem_key)
            or_models = get_openrouter_models()
            or_info = get_openrouter_key_info(or_key)
            
            resp = {
                'gemini': {
                    'models': gem_models,
                    'limits': {
                        'rpm': '15 RPM',
                        'tpm': '1,000,000 TPM',
                        'rpd': '1,500 RPD'
                    }
                },
                'openrouter': {
                    'models': or_models,
                    'key_info': or_info.get('data', {})
                }
            }
            body = json.dumps(resp, ensure_ascii=False).encode('utf-8')
            self.send_response(200)
            self.send_header('Content-Type', 'application/json; charset=utf-8')
            self.send_cors_headers()
            self.end_headers()
            self.wfile.write(body)
            return
            
        self.send_response(404)
        self.end_headers()

    def do_POST(self):
        length = int(self.headers.get('Content-Length', 0))
        raw_body = self.rfile.read(length)
        
        try:
            req_data = json.loads(raw_body.decode('utf-8'))
        except Exception as e:
            self.send_response(400)
            self.send_cors_headers()
            self.end_headers()
            self.wfile.write(json.dumps({'error': f'Invalid JSON: {e}'}).encode('utf-8'))
            return
            
        if self.path == '/chat':
            provider = req_data.get('provider', 'gemini')
            model = req_data.get('model', 'gemini-3.5-flash-lite')
            messages = req_data.get('messages', [])
            web_search = bool(req_data.get('web_search', False))
            
            gem_key = req_data.get('gemini_api_key') or self.headers.get('X-Gemini-Key') or DEFAULT_GEMINI_KEY
            or_key = req_data.get('openrouter_api_key') or self.headers.get('X-OpenRouter-Key') or DEFAULT_OPENROUTER_KEY
            
            try:
                last_user_text = ''
                for m in reversed(messages):
                    if m.get('role') == 'user':
                        parts = m.get('parts', [])
                        for p in parts:
                            if isinstance(p, str):
                                last_user_text += ' ' + p
                            elif isinstance(p, dict) and 'text' in p:
                                last_user_text += ' ' + p['text']
                        if last_user_text:
                            break

                if provider == 'gemini':
                    res = handle_chat_gemini(gem_key, model, messages, web_search=web_search)
                else:
                    res = handle_chat_openrouter(or_key, model, messages, web_search=web_search)
                    
                res = enrich_response(res, last_user_text)
                resp_bytes = json.dumps(res, ensure_ascii=False).encode('utf-8')
                self.send_response(200)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(resp_bytes)
            except urllib.error.HTTPError as e:
                err_content = e.read().decode('utf-8', errors='ignore')
                logging.error(f'Upstream HTTPError {e.code}: {err_content}')
                self.send_response(e.code)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(json.dumps({'error': err_content, 'code': e.code}).encode('utf-8'))
            except Exception as e:
                logging.error(f'Internal chat error: {e}')
                self.send_response(500)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(json.dumps({'error': str(e)}).encode('utf-8'))
            return
            
        elif self.path == '/transcribe':
            audio_b64 = req_data.get('audio_base64', '')
            mime_type = req_data.get('mime_type', 'audio/wav')
            gem_key = req_data.get('gemini_api_key') or DEFAULT_GEMINI_KEY
            
            try:
                trans_msg = [{
                    'role': 'user',
                    'parts': [
                        'Внимательно прослушай эту аудиозапись и расшифруй её текст дословно на русском языке. Напиши строго только распознанные слова. Если там тишина, шум или ничего не понятно — напиши одно слово: [тишина]',
                        {'audio_base64': audio_b64, 'mime_type': mime_type}
                    ]
                }]
                # We use gemini-3.5-flash-lite which supports audio input natively
                res = handle_chat_gemini(gem_key, 'gemini-3.5-flash-lite', trans_msg, web_search=False)
                transcript = res.get('reply', '').strip()
                if transcript.lower() in ('[тишина]', 'тишина', 'тишина.'):
                    transcript = ''
                resp_bytes = json.dumps({'transcript': transcript}, ensure_ascii=False).encode('utf-8')
                self.send_response(200)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(resp_bytes)
            except Exception as e:
                logging.error(f'Transcription error: {e}')
                self.send_response(500)
                self.send_header('Content-Type', 'application/json')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(json.dumps({'error': str(e)}).encode('utf-8'))
            return

        elif self.path == '/live_audio':
            # Full Live Audio-in / Audio-out Pipeline
            audio_b64 = req_data.get('audio_base64', '')
            mime_type = req_data.get('mime_type', 'audio/wav')
            gem_key = req_data.get('gemini_api_key') or DEFAULT_GEMINI_KEY
            
            try:
                # Step 1: Understand voice prompt and generate intelligent answer
                live_msg = [{
                    'role': 'user',
                    'parts': [
                        'Ты дружелюбный и умный голосовой собеседник в реальном времени. Внимательно прослушай аудио пользователя. Ответь кратко, емко, живо и по существу на русском языке (1-2 полных предложения):',
                        {'audio_base64': audio_b64, 'mime_type': mime_type}
                    ]
                }]
                res = handle_chat_gemini(gem_key, 'gemini-3.5-flash-lite', live_msg, web_search=False)
                text_reply = res.get('reply', '').strip()
                logging.info(f'Live text reply: {text_reply}')
                
                # Step 2: Synthesize voice response into natural WAV
                audio_reply_b64 = synthesize_gemini_voice(gem_key, text_reply)
                
                resp_obj = {
                    'text_reply': text_reply,
                    'audio_reply_base64': audio_reply_b64,
                    'mime_type': 'audio/wav'
                }
                resp_bytes = json.dumps(resp_obj, ensure_ascii=False).encode('utf-8')
                self.send_response(200)
                self.send_header('Content-Type', 'application/json; charset=utf-8')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(resp_bytes)
            except Exception as e:
                logging.error(f'Live audio error: {e}')
                self.send_response(500)
                self.send_header('Content-Type', 'application/json')
                self.send_cors_headers()
                self.end_headers()
                self.wfile.write(json.dumps({'error': str(e)}).encode('utf-8'))
            return

        self.send_response(404)
        self.end_headers()

class ThreadingSimpleServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True

def run():
    port = 8088
    server = ThreadingSimpleServer(('0.0.0.0', port), AIProxyHandler)
    logging.info(f'AI Multi-Provider Proxy listening on port {port}')
    server.serve_forever()

if __name__ == '__main__':
    run()
