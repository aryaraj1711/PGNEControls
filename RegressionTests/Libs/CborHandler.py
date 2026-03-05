import cbor2
import json

def cbor2json(bytes):
    # Deserialize a bytestring
    # barray = bytearray.fromhex(bytes)
    obj = cbor2.loads(bytes)
    json_string= json.dumps(obj)
    print(json_string)
    return json_string

def main():
    try:
        bytes = bytearray.fromhex("a3 62 56 4e 01 62 52 43 1a 00 00 00 00 62 44 54 a4 64 44 43 43 50 65 34 2e 38 2e 30 63 47 50 43 65 34 2e 38 2e 30 66 4b 45 52 4e 45 4c 71 34 2e 31 35 2e 30 2d 37 32 2d 67 65 6e 65 72 69 63 66 53 45 43 55 52 45 63 59 45 53")
        loadCbor(bytes)
    except KeyboardInterrupt as e:
        exit(0)


if __name__ == "__main__":
    main()
