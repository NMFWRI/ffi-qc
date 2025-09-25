SELECT e.SampleEvent_Date,
       p.MacroPlot_Name,
       ga.PlantBasal,
       ga.Bole,
       ga.Litter,
       ga.BareSoil,
       ga.Rock,
       ga.Gravel,
       ga.Comment,
       CONCAT(
        CASE
            WHEN (ga.PlantBasal + ga.Bole + ga.Litter + ga.BareSoil + ga.Rock + ga.Gravel) <> 100 THEN
                'Cover does not sum to 100%'
       END
       ) Errors
FROM ground_attr ga
    LEFT JOIN event e ON e.SampleEvent_GUID = ga.SampleData_SampleEvent_GUID
    LEFT JOIN plot p ON p.MacroPlot_GUID = e.SampleEvent_Plot_GUID
WHERE (ga.PlantBasal + ga.Bole + ga.Litter + ga.BareSoil + ga.Rock + ga.Gravel) <> 100