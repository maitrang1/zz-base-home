# How to use px-imag-batc
Every command below works the same on Windows, Linux and macOS.

## See what it would convert
```
px-imag-batc runz --nich cars
```
Lists the JPEGs still to make. Nothing is written.

## Convert
```
px-imag-batc runz --nich cars --live
```
Makes up to 40 JPEGs (newest photos first). Run it again for the next 40.

## Convert one file
```
px-imag-batc conv --in photo.jxl --chan fbmp --out photo.jpg --live
```
Without `--live` it only shows the sizes.

## Look at the results
```
px-imag-batc stat --nich cars
px-imag-batc list --nich cars
```

## Change sizes or quality
Edit `pres_list` in `aa-conf-main.json`, e.g. `"fbmp:1600:80"` = longest side 1600 px, quality 80. A new preset name makes new JPEGs; an old preset keeps its files.

## Exit codes
0 ok (also nothing to do) · 1 failed · 2 usage, partner not set, unknown niche or preset · 4 blocked (another run, unknown DB).
