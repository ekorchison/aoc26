SELECT arrayProduct(groupArray(i))
FROM
(
    SELECT
        toInt32(line) AS i,
        count(1) AS c
    FROM url('https://raw.githubusercontent.com/ekorchison/aoc26/refs/heads/main/day1/1.txt', 'LineAsString')
    GROUP BY ALL
    ORDER BY c DESC
    LIMIT 3
)