def decode_escpos(filename):
    with open(filename, "rb") as f:
        data = f.read()

    # ESC/POS commands start with 0x1B or 0x1D, we’ll strip them
    readable = ""
    skip = False
    for b in data:
        if b in (0x1B, 0x1D):  # ESC or GS
            skip = True
            continue
        if skip:
            # usually the next byte(s) are command parameters
            skip = False
            continue
        if 32 <= b <= 126 or b in (10, 13):  # printable ASCII or newline
            readable += chr(b)

    return readable


if __name__ == "__main__":
    text = decode_escpos("print_test.bin")
    print("Decoded text from ESC/POS:")
    print("--------------------------------")
    print(text)
