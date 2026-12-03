WITH
    'vobbovyoybbvvryoyovbbrrbvvbbbyvyrboybyoovbybvbbborroovvvbvoyvovoybyybooybyyovvbbyoyroyobryryryyobovbbvyoyyyovorooyorbyobybrovbovoryrybbvvvbrbyoboyrroyybyrbvoorbovvbbryyoobovrobovrbyyyyvbrorryyorroryoyroobrvoyrbrybobbbbrvrrbbvrvvvorrvrovbrrbbrovvyrbovborbrrorybrvrvroyyboobroroorbovrvbrbvvbbooryoyryyvoobrboybvyyrbvyyyobvborvroovyyrybbrrbvobbbbrvrbroybbyyoybvboooobrovrorybovbbyybvvybrrbrbvyrrboboyroyoyybybrbyyrvroyrbrbovbbbbvoyoyrrrybbybbbbybbrrorbobooyoyryybbobobbbbrbbyyvbybrrovybvbrobybbyrvyobyyvrobybroboobrrbyobbvbvbrorvovyobvvovorvbovoroboboyyrobbrvvrbvbovyyoyvboobryyoorboyooybybyoroybobvyorybbrrboboobvobvrrybyvvobrybrrrbbybbyybbvborbbvbbbbvrybbvbrovyvyybroooyoyyrrvoybobybyyobbyvvobobbyyrbbrbvyrbyybboobvrbovyovvboyboyoybboyrvooorboobbboybvyrorryovrbyborrroorrvryyobyyoorvrbyvvyvbovvobvbrryyyybbrbrrybyvrbvrrrryoybrrrbyyvorybrryyobvbbvryryyroyrroooybrybbroovryovbyobybbbbboyrbovyrbrrbryrryrorbbrobbybyobvoybybvbrbyyyyryboobvyyvyy' AS input,
    map('r', 0, 'o', 1, 'y', 2, 'g', 3, 'b', 4, 'v', 5) AS rainbow,
    shaping AS
    (
        SELECT
            splitByString('', input) AS steps, -- ['v', 'o', 'b']
            arraySort(x -> (-1 * (positiveModulo((rainbow[x]) - 1, 6) + 1)), steps) AS sorted_steps, -- optimal order is same colour, starting with r
            arrayJoin(arrayZip(arrayEnumerate(sorted_steps), sorted_steps)) AS s, -- (1, 'v'),(2, 'o'),(3, 'b')
            s.1 AS i, -- 1, 2, 3
            s.2 AS pos, -- v, o, b
            lag(pos, 1, 'r') OVER (ORDER BY i ASC) AS last_pos, -- r, v, o
            positiveModulo((rainbow[pos]) - (rainbow[last_pos]), 6) AS naive_distance, -- how far forward this step?
            positiveModulo(((rainbow[pos]) - (rainbow[last_pos])) - 1, 6) + 1 AS distance -- Corrected for r->r being 6
    )
SELECT sum(distance)
FROM shaping
