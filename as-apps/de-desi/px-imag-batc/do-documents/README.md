# px-imag-batc
The photo converter: JPEG XL photos in, one JPEG per channel out.

## What it does
Zalo sends photos as JPEG XL, which Facebook Marketplace, Zalo and most sites refuse. It turns each downloaded photo into the JPEG every channel needs (resized, compressed) and keeps the original. Everything is built into one program, on every system.

## Requirements
Windows, Linux or macOS. Photos downloaded by mb-medi-bund on the same machine.

## Quick start
```
px-imag-batc stat --nich cars
px-imag-batc runz --nich cars
px-imag-batc runz --nich cars --live
px-imag-batc conv --in photo.jxl --chan fbmp --out photo.jpg --live
```
`runz` and `conv` alone are practice runs: nothing is written.

## License
PolyForm Noncommercial 1.0.0: free for personal use, paid for commercial use. See [LICENSE](LICENSE). The bundled decoder libraries keep their own licenses.
