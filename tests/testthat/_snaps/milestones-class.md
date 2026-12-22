# snapshot: print() of a few milestones

    Code
      print(milestone()[milestone()$mid %in% c(1, 80, 89), ], width = 70)
    Output
      # 3 milestones, 6200 BC to 1801
        1  6200 BC  Oldest known map?
       80  1786     Bar chart, line graph invented
       89  1801     Pie chart
      # Full entries: print_milestone(); the table: as.data.frame().

