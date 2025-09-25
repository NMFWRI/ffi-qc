SELECT DISTINCT e.SampleEvent_Date,
                p.MacroPlot_Name,
                ta.TagNo,
                ta.StemNum,
                ta.Status,
                ta.Species,
                ta.DBH,
                ta.Ht,
                ta.LiCrBHt,
                ta.CharHt,
                ta.ScorchHt,
                ta.NuLiStems,
                ta.NuDeStems,
                ta.Comment,
                ta.DecayCl,
                ta.DRC,
                ta.DamCd1,
--                 d1.DamageCode,
--                 ta.DamSev1,
                ta.DamCd2,
--                 d2.DamageCode,
--                 ta.DamSev2,
                ta.DamCd3,
--                 d3.DamageCode,
--                 ta.DamSev3,
                ta.DamCd4,
--                 d4.DamageCode,
--                 ta.DamSev4,
                ta.DamCd5,
--                 d5.DamageCode,
--                 ta.DamSev5,
                CONCAT(
                        CASE
                            WHEN ta.DBH < 0.1 THEN
                                'Check DBH: low value, '
                            END,
                        CASE
                            WHEN ta.DBH IS NULL THEN
                                'Missing DBH value, '
                            END,
                        CASE
                            WHEN ta.DBH > 45 THEN
                                'Check DBH: high value, '
                            END,
                        CASE
                            WHEN ta.Ht IS NULL THEN
                                'Missing Height value, '
                            END,
                        CASE
                            WHEN ta.LiCrBHt > ta.Ht THEN
                                'Check LiCrBH: larger than Height, '
                            END,
                        CASE
                            WHEN ta.Status = 'L' AND ta.LiCrBHt IS NULL THEN
                                'Live tree with no LiCrBHt, '
                            END,
                        CASE
                            WHEN ta.Status = 'D' AND ta.LiCrBHt IS NOT NULL THEN
                                'Dead tree with LiCrBHt, '
                            END,
                        CASE
                            WHEN ta.Status = 'L' AND ta.NuLiStems IS NULL THEN
                                'Live tree with no live stems, '
                            END,
                        CASE
                            WHEN ta.Status = 'D' AND ta.NuDeStems IS NULL THEN
                                'Dead tree with no dead stems, '
                            END,
                        CASE
                            WHEN ta.Status = 'S' AND ta.DamCd1 IS NULL AND ta.DamCd2 IS NULL AND ta.DamCd3 IS NULL
                                AND ta.Comment IS NULL THEN
                                'Sick trees require Damage Code or Comment, '
                            END,
                        CASE
                            WHEN ta.Status = 'D' AND e.SampleEvent_Date > '2024/12/31' AND DecayCl IS NULL THEN
                                'Snags require decay class, '
                            END,
                        CASE
                            WHEN ta.Status IN ('H', 'U') THEN
                                'Outdated Status code, '
                            END,
                        CASE
                            WHEN ta.Ht > 150 THEN
                                'Check height: this thing is huge!, '
                            END,
                        CASE
                            WHEN ta.DamCd1 IS NOT NULL AND d1.DamageCode IS NULL THEN
                                'DamCd1 is invalid, '
                            END,
                        CASE
                            WHEN ta.DamCd2 IS NOT NULL AND d2.DamageCode IS NULL THEN
                                'DamCd2 is invalid, '
                            END,
                        CASE
                            WHEN ta.DamCd3 IS NOT NULL AND d3.DamageCode IS NULL THEN
                                'DamCd3 is invalid, '
                            END,
                        CASE
                            WHEN ta.DamCd4 IS NOT NULL AND d4.DamageCode IS NULL THEN
                                'DamCd4 is invalid, '
                            END,
                        CASE
                            WHEN ta.DamCd5 IS NOT NULL AND d5.DamageCode IS NULL THEN
                                'DamCd5 is invalid, '
                            END,
                        CASE
                            WHEN (ta.CharHt IS NOT NULL OR ta.ScorchHt IS NOT NULL) AND (ta.DamCd1 <> '30000'
                                AND ta.DamCd2 <> '30000' AND ta.DamCd3 <> '30000' AND ta.DamCd4 <> '30000'
                                AND ta.DamCd5 <> '30000') THEN
                                'Needs DamCd 30000, '
                            END,
                        CASE
                            WHEN ta.CharHt IS NULL AND (ta.DamCd1 = '30000' OR ta.DamCd2 = '30000'
                                OR ta.DamCd3 = '30000' OR ta.DamCd4 = '30000' OR ta.DamCd5 = '30000') THEN
                                'Burned tree needs CharHt, '
                            END,
                        CASE
                            WHEN ta.Comment LIKE '%fork%' AND (ta.DamCd1 <> '99004' AND ta.DamCd2 <> '99004'
                                AND ta.DamCd3 <> '99004' AND ta.DamCd4 <> '99004' AND ta.DamCd5 <> '99004') THEN
                                'Check comment: needs fork damage code, '
                            END,
                        CASE
                            WHEN NOT (ta.Species LIKE 'QU%' OR ta.Species LIKE 'JU%' OR ta.Species LIKE 'QUGA%')
                                AND ta.DRC IS NOT NULL THEN
                                'Check DRC/Species, '
                            END,
                        CASE
                            WHEN (ta.Comment IS NULL AND ta.DRC IS NOT NULL
                                AND ((ta.NuLiStems + ta.NuDeStems) > 1)) THEN
                                'Check status: Needs individual DRC values, '
                            END,
                        CASE
                            WHEN (ta.DamCd1 IS NOT NULL AND ta.DamSev1 IS NULL AND ta.Comment IS NULL
                                AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
                                OR (ta.DamCd2 IS NOT NULL AND ta.DamSev2 IS NULL AND ta.Comment IS NULL
                                    AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
                                OR (ta.DamCd3 IS NOT NULL AND ta.DamSev3 IS NULL AND ta.Comment IS NULL
                                    AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
                                OR (ta.DamCd4 IS NOT NULL AND ta.DamSev4 IS NULL AND ta.Comment IS NULL
                                    AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
                                OR (ta.DamCd5 IS NOT NULL AND ta.DamSev5 IS NULL AND ta.Comment IS NULL
                                    AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL) THEN
                                'Check DamCd: needs severity/comment, '
                            END,
                        CASE
                            WHEN (ta.Comment LIKE '%sick%' AND ta.Status <> 'S') THEN
                                'Check status: comment includes ''sick'', '
                        END,
                        CASE
                            WHEN (SELECT MAX(ta2.StemNum)
                                   FROM tree_attr ta2
                                   WHERE ta.SampleData_SampleEvent_GUID=ta2.SampleData_SampleEvent_GUID
                                   AND ta.TagNo=ta2.TagNo) = 1 THEN
                                CASE WHEN ta.DBH < 1 AND ta.DRC IS NULL THEN
                                        'Check DBH/DRC/Tag Number, '
                                ELSE
                                    CASE WHEN ta.DBH < 1 AND ta.Species LIKE 'QU%' THEN
                                       'Check DRC/DBH conversion: Oaks must be > 1 inch converted DBH, '
                                    ELSE

                                        CASE WHEN (ta.NuLiStems + ta.NuDeStems) > 1
                                            AND (ta.DRC IS NULL OR ta.Comment IS NULL) THEN
                                            'Check Stem Numbers/DRC/Comments, '
                                    END
                                END
                            END
                        END

                ) Errors

FROM tree_attr ta
         LEFT JOIN event e ON e.SampleEvent_GUID = ta.SampleData_SampleEvent_GUID
         LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
         LEFT JOIN dam_codes d1 ON d1.DamageCode = ta.DamCd1
         LEFT JOIN dam_codes d2 ON d2.DamageCode = ta.DamCd2
         LEFT JOIN dam_codes d3 ON d3.DamageCode = ta.DamCd3
         LEFT JOIN dam_codes d4 ON d4.DamageCode = ta.DamCd4
         LEFT JOIN dam_codes d5 ON d5.DamageCode = ta.DamCd5
-- WHERE (ta.Status = 'L' AND ta.LiCrBHt IS NULL)
--    OR ta.DBH < 0.1
--    OR ta.DBH IS NULL
--    OR ta.DBH > 45
--    OR ta.Ht IS NULL
--    OR ta.LiCrBHt > ta.Ht
--    OR (ta.Status = 'L' AND ta.LiCrBHt IS NULL)
--    OR (ta.Status = 'D' AND ta.LiCrBHt IS NOT NULL)
--    OR (ta.Status = 'L' AND ta.NuLiStems IS NULL)
--    OR (ta.Status = 'D' AND ta.NuDeStems IS NULL)
--    OR (ta.Status = 'S' AND ta.DamCd1 IS NULL AND ta.DamCd2 IS NULL AND ta.DamCd3 IS NULL
--     AND ta.DamCd4 IS NULL AND ta.DamCd5 IS NULL AND ta.Comment IS NULL)
--    OR (ta.Status = 'D' AND e.SampleEvent_Date > '2024/12/31' AND DecayCl IS NULL)
--    OR ta.Status IN ('H', 'U')
--    OR ta.Ht > 150
--    OR ((ta.DamCd1 IS NOT NULL AND d1.DamageCode IS NULL)
--     OR (ta.DamCd2 IS NOT NULL AND d2.DamageCode IS NULL)
--     OR (ta.DamCd3 IS NOT NULL AND d3.DamageCode IS NULL)
--     OR (ta.DamCd4 IS NOT NULL AND d4.DamageCode IS NULL)
--     OR (ta.DamCd5 IS NOT NULL AND d5.DamageCode IS NULL))
--    OR ((ta.CharHt IS NOT NULL OR ta.ScorchHt IS NOT NULL)
--     AND (ta.DamCd1 = '30000' OR ta.DamCd2 = '30000'
--         OR ta.DamCd3 = '30000' OR ta.DamCd4 = '30000' OR ta.DamCd5 = '30000'))
--    OR (ta.CharHt IS NULL AND (ta.DamCd1 = '30000' AND ta.DamCd2 = '30000'
--     OR ta.DamCd3 = '30000' OR ta.DamCd4 = '30000' OR ta.DamCd5 = '30000'))
--    OR (ta.Comment LIKE '%fork%' AND (ta.DamCd1 <> '99004' AND ta.DamCd2 <> '99004'
--     AND ta.DamCd3 <> '99004' AND ta.DamCd4 <> '99004' AND ta.DamCd5 <> '99004'))
--    OR ((ta.Species LIKE 'QU%' OR ta.Species LIKE 'JU%' OR ta.Species LIKE 'QUGA%') AND ta.DRC IS NOT NULL)
--    OR ((ta.CharHt IS NOT NULL OR ta.ScorchHt IS NOT NULL)
--     AND (ta.DamCd1 <> '30000' AND ta.DamCd2 <> '30000' AND ta.DamCd3 <> '30000'
--         AND ta.DamCd4 <> '30000' AND ta.DamCd5 <> '30000'))
--    OR ((ta.DamCd1 IS NOT NULL AND ta.DamSev1 IS NULL AND ta.Comment IS NULL
--         AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
--        OR (ta.DamCd2 IS NOT NULL AND ta.DamSev2 IS NULL AND ta.Comment IS NULL
--         AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
--        OR (ta.DamCd3 IS NOT NULL AND ta.DamSev3 IS NULL AND ta.Comment IS NULL
--         AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
--        OR (ta.DamCd4 IS NOT NULL AND ta.DamSev4 IS NULL AND ta.Comment IS NULL
--         AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL)
--        OR (ta.DamCd5 IS NOT NULL AND ta.DamSev5 IS NULL AND ta.Comment IS NULL
--         AND ta.CharHt IS NULL AND ta.ScorchHt IS NULL))
--     OR (ta.Comment IS NULL AND ta.DRC IS NOT NULL
--                                 AND ((ta.NuLiStems + ta.NuDeStems) > 1))
--     OR (ta.Comment LIKE '%sick%' AND ta.Status <> 'S')
--     OR (
--         (
--         (SELECT MAX(ta2.StemNum)
--            FROM tree_attr ta2
--            WHERE ta.SampleData_SampleEvent_GUID=ta2.SampleData_SampleEvent_GUID
--            AND ta.TagNo=ta2.TagNo) = 1)
--         AND ((ta.DBH < 1 AND ta.DRC IS NULL)
--             OR (ta.DBH < 1 AND ta.Species LIKE 'QU%')
--             OR ((ta.NuLiStems + ta.NuDeStems) > 1
--                 AND (ta.DRC IS NULL OR ta.Comment IS NULL))
--             )
--         )

ORDER BY SampleEvent_Date DESC, ta.TagNo ASC