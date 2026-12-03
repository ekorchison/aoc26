WITH
    to_coords AS
    (
        SELECT
            line,
            row_number() OVER () AS lineno,
            splitByString('', line) AS array_of_chars, -- ['.', '.', '#']
            arrayMap(x -> if(x = '#', 1, 0), array_of_chars) AS array_of_bools, -- [0, 0, 1]
            arrayFilter((i, x) -> (x = 1), arrayEnumerate(array_of_bools), array_of_bools) AS tree_indexes, -- array indexes of 1s  [3]
            arrayMap(x -> (x, lineno), tree_indexes) AS tree_coords -- [(3,1)]
        FROM url('https://raw.githubusercontent.com/ekorchison/aoc26/refs/heads/main/day3/input.txt', 'LineAsString')
    ),
    to_coord_array AS
    (
        SELECT arrayFlatten(groupArray(tree_coords)) AS list_of_coords
        FROM to_coords
        GROUP BY ALL
    ),
    to_coord_table AS
    (
        SELECT arrayJoin(list_of_coords) AS x_y
        FROM to_coord_array
    ),
    horizontal_edges AS
    (
        SELECT
            l.x_y AS left,
            r.x_y AS right,
            (r.x_y.1) - (l.x_y.1) AS h_len
        FROM to_coord_table AS l
        INNER JOIN to_coord_table AS r ON ((r.x_y.2) = (l.x_y.2)) AND ((r.x_y.1) > (l.x_y.1))
    ),
    vertical_edges AS
    (
        SELECT
            t.x_y AS `top`,
            b.x_y AS bottom,
            (b.x_y.2) - (t.x_y.2) AS v_len
        FROM to_coord_table AS t
        INNER JOIN to_coord_table AS b ON ((t.x_y.1) = (b.x_y.1)) AND ((b.x_y.2) > (t.x_y.2))
    ),
    corners AS
    (
        SELECT *
        FROM horizontal_edges AS h
        INNER JOIN vertical_edges AS v ON h.left = v.`top`
        WHERE h_len = v_len
    )
SELECT *
FROM corners AS c
INNER JOIN vertical_edges AS v ON (v.`top` = c.right) AND (v.v_len = c.v_len)
