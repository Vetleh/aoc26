# Each sample contains elapsed microseconds and peak RSS in KiB.
{
    # Welford's algorithm keeps variance stable when the samples are close.
    delta = $1 - mean
    mean += delta / NR
    m2 += delta * ($1 - mean)
    if ($2 > peak) peak = $2
}
END {
    if (NR == 0) exit 1
    sd = (NR > 1 && m2 > 0) ? sqrt(m2 / (NR - 1)) : 0
    printf "%.2f | %.2f | %.0f\n", mean, sd, peak
}
