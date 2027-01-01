import urllib.request, json, sys
sys.stdout.reconfigure(encoding="utf-8")
data = json.load(open(r"D:\shivaraj\MPM\MyAstro app\backend\test_kundli.json", encoding="utf-8"))
req = urllib.request.Request("http://localhost:3001/api/kundli/calculate", data=json.dumps(data).encode("utf-8"), headers={"Content-Type": "application/json"})
try:
    r = urllib.request.urlopen(req)
    print(r.read().decode("utf-8"))
except urllib.error.HTTPError as e:
    print("HTTP Error:", e.code)
    print(e.read().decode("utf-8"))
