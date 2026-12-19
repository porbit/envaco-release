#!/usr/bin/env python3
"""Write index.html: a human-readable list of the signed modules in index-production.json."""
import datetime, html, json, sys
from pathlib import Path

root = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
outer = json.loads((root / "index-production.json").read_text())
index = json.loads(outer["index"])
fmt = lambda t: datetime.datetime.fromtimestamp(t, datetime.timezone(datetime.timedelta(hours=7))).strftime("%d/%m/%Y %H:%M")
rows = []
for m in sorted(index["modules"], key=lambda m: (m["module_id"], m["version"])):
    ota = "Có" if m["module_id"].startswith("com.porbit.envaco.course.") else "Không (theo bản app)"
    name = m["url"].rsplit("/", 1)[-1]
    rows.append(f"<tr><td><code>{html.escape(m['module_id'])}</code></td><td>{html.escape(m['version'])}</td>"
                f"<td>{ota}</td><td>{m['size']:,}</td><td><a href=\"{html.escape(name)}\">{html.escape(name)}</a>"
                f"<br><code class=s>{m['sha256']}</code></td></tr>")
page = f"""<!doctype html><html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Envaco — kho phát hành module</title><meta name="robots" content="noindex">
<style>body{{font-family:-apple-system,system-ui,sans-serif;max-width:980px;margin:2rem auto;padding:0 1rem;line-height:1.5;color:#3b2a20}}
table{{border-collapse:collapse;width:100%}}td,th{{border-bottom:1px solid #eee;padding:.4rem;text-align:left;vertical-align:top}}code.s{{font-size:.75em;color:#777;word-break:break-all}}</style></head><body>
<h1>Envaco — kho phát hành module</h1>
<p>Kho công khai, chỉ đọc. Mỗi gói <code>.uim</code> là nội dung khai báo (màn hình, bài học, bản dịch) được ký Ed25519, không chứa mã thực thi gốc.
App Envaco 1.1.0 trở lên chỉ tải bản mới của <strong>module khóa học</strong> (<code>com.porbit.envaco.course.*</code>), chỉ qua HTTPS từ địa chỉ này, và kiểm tra chữ ký, SHA-256, kênh, hạn, chống hạ cấp trước khi dùng ở lần mở app sau. Hình ảnh và âm thanh nằm sẵn trong app.</p>
<p>Chỉ mục đã ký: <a href="index-production.json">index-production.json</a> · kênh <code>{index['channel']}</code> · số thứ tự {index['sequence']} · phát hành {fmt(index['issued_at'])} · hết hạn {fmt(index['expires_at'])} (giờ Việt Nam) · khóa ký <code>{outer['key_id']}</code>.</p>
<table><tr><th>Module</th><th>Phiên bản</th><th>Cập nhật qua mạng</th><th>Byte</th><th>Gói và SHA-256</th></tr>
{''.join(rows)}</table>
<p>Mã nguồn ứng dụng và quy trình: <a href="https://github.com/porbit/envaco-release">github.com/porbit/envaco-release</a>.</p>
</body></html>
"""
(root / "index.html").write_text(page)
print(f"index.html: {len(rows)} module(s)")
