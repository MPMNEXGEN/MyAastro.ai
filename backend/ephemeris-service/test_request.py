import urllib.request, json
data = json.load(open(r"D:\shivaraj\MPM\MyAstro app\backend\ephemeris-service\test.json"))
req = urllib.request.Request("http://localhost:5000/api/ephemeris/calculate", data=json.dumps(data).encode(), headers={"Content-Type": "application/json"})
try:
    r = urllib.request.urlopen(req)
    print(r.read().decode())
except urllib.error.HTTPError as e:
    print("HTTP Error:", e.code)
    print(e.read().decode())
