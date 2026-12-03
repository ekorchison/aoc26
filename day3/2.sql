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
    initial_edge AS
    (
        SELECT
            v_a.x_y AS va,
            v_b.x_y AS vb,
            ((v_b.x_y.1) - (v_a.x_y.1)) AS dx,
            ((v_b.x_y.2) - (v_a.x_y.2)) AS dy
        FROM to_coord_table AS v_a
        INNER JOIN to_coord_table AS v_b ON ((v_b.x_y.1) > (v_a.x_y.1)) AND ((v_b.x_y.2) >= (v_a.x_y.2)) -- force the first edge to be at an angle between 90 and 180 degrees
    ),
    corner AS
    (
        SELECT
            va,
            vb,
            dx,
            dy,
            x_y AS vc
        FROM initial_edge
        INNER JOIN to_coord_table AS v_c ON ((v_c.x_y.1) = ((va.1) - dy)) AND ((v_c.x_y.2) = ((va.2) + dx))
    )
SELECT *
FROM corner
INNER JOIN to_coord_table AS v_d ON ((v_d.x_y.1) = ((vb.1) - dy)) AND ((v_d.x_y.2) = ((vb.2) + dx))
