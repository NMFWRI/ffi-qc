SELECT DISTINCT e.SampleEvent_Date,
                p.MacroPlot_Name,
                ts.MacroPlotSize,
                ts.SnagPlotSize,
                CONCAT(
                        CASE
                            WHEN ts.MacroPlotSize <> 0.1 THEN
                                'MacroPlotSize is not 0.1, '
                            END,
                        CASE
                            WHEN ts.BrkPntDia <> 1 THEN
                                'Break Point Diameter is not 1, '
                            END,
                        CASE
                            WHEN ts.SnagPlotSize <> 0.1 THEN
                                'Snag Plot Size is not 0.1, '
                            END
                ) Errors


FROM tree_sample ts
         LEFT JOIN event e ON e.SampleEvent_GUID = ts.SampleData_SampleEvent_GUID
         LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE ts.MacroPlotSize <> 0.1
   OR ts.BrkPntDia <> 1
   OR ts.SnagPlotSize <> 0.1