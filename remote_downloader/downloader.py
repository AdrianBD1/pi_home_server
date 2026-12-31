from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import subprocess

DESTINATIONS = {
    "admin": "/mnt/Disk2/Admin/Pending_downloads",
    "public": "/mnt/Disk2/Public/Pending_downloads"
}

VIDEO_SITES = (
    "youtube.com", "youtu.be", "tiktok.com", "instagram.com",
    "twitter.com", "x.com", "facebook.com", "twitch.tv", "reddit.com"
)


class DownloadHandler(BaseHTTPRequestHandler):
    def do_POST(self):
        content_length = int(self.headers.get('Content-Length', 0))
        post_data = self.rfile.read(content_length)

        try:
            data = json.loads(post_data.decode('utf-8'))
            url = data.get('url', '').strip()
            dest_key = data.get('dest', 'public').lower()
        except Exception:
            url = ''
            dest_key = 'public'

        # Fallback to 'public' if destination key is unknown
        if dest_key not in DESTINATIONS:
            dest_key = "public"
        dest_dir = DESTINATIONS[dest_key]

        if url:
            if any(site in url.lower() for site in VIDEO_SITES):
                cmd = ["/usr/local/bin/yt-dlp", "--no-playlist", "-P", dest_dir, url]
            else:
                cmd = ["aria2c", "-d", dest_dir, "-x", "4", "-s", "4", url]

            print(f"Running: {' '.join(cmd)}", flush=True)
            subprocess.Popen(cmd)

            self.send_response(200)
            self.send_header('Content-type', 'application/json')
            self.end_headers()
            self.wfile.write(json.dumps({"status": "ok", "dest": dest_key}).encode())
        else:
            self.send_response(400)
            self.end_headers()


if __name__ == '__main__':
    print("Remote download server listening on port 8888...", flush=True)
    HTTPServer(('0.0.0.0', 8888), DownloadHandler).serve_forever()
