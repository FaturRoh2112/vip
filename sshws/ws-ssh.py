import socket, threading

LISTEN_HOST = "0.0.0.0"
LISTEN_PORT = 10015
TARGET_HOST = "127.0.0.1"
TARGET_PORT = 22

def pipe(src, dst):
    try:
        while True:
            data = src.recv(16384)
            if not data:
                break
            dst.sendall(data)
    except Exception:
        pass
    finally:
        try:
            src.close()
        except Exception:
            pass
        try:
            dst.close()
        except Exception:
            pass

def handle_client(client):
    try:
        buf = b""
        while b"\r\n\r\n" not in buf and len(buf) < 8192:
            chunk = client.recv(1024)
            if not chunk:
                client.close()
                return
            buf += chunk

        resp = b"HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\n\r\n"
        client.sendall(resp)

        if b"\r\n\r\n" in buf:
            after = buf.split(b"\r\n\r\n", 1)[1]
        else:
            after = b""

        remote = socket.create_connection((TARGET_HOST, TARGET_PORT), timeout=10)
        if after:
            remote.sendall(after)

        threading.Thread(target=pipe, args=(client, remote), daemon=True).start()
        threading.Thread(target=pipe, args=(remote, client), daemon=True).start()
    except Exception:
        try:
            client.close()
        except Exception:
            pass

srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind((LISTEN_HOST, LISTEN_PORT))
srv.listen(128)
while True:
    c, _ = srv.accept()
    threading.Thread(target=handle_client, args=(c,), daemon=True).start()
