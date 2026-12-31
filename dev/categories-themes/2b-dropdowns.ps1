# Drop-down lists for the yellow columns of a themes workbook, with a message listing the
# choices when a cell is selected (openxlsx can't add these messages). Needs Excel. Run after
# 2-make-review-sheet.R, with full paths:
#   powershell -File 2b-dropdowns.ps1 <workbook> <new workbook>
param([string]$In, [string]$Out)
$ErrorActionPreference = 'Stop'
if (Test-Path $Out) { throw "$Out exists: not overwritten" }
$xl = New-Object -ComObject Excel.Application      # a separate Excel, not one already open
try {
  $xl.Visible = $false; $xl.DisplayAlerts = $false
  $wb = $xl.Workbooks.Open($In, 0, $true)
  $ws = $wb.Worksheets.Item('Codes')
  $themes = 'Forms,Content,Technology,Theory,Standards,Dissemination'
  $what = "Forms: new kinds of graph or map`nContent: data collection`nTechnology: printing, computing`n" +
          "Theory: probability, models`nStandards: perception, rules`nDissemination: books, software, use"
  function Set-List($range, $list, $title, $msg) {
    $v = $ws.Range($range).Validation
    $v.Delete()
    [void]$v.Add(3, 1, 1, $list)
    $v.IgnoreBlank = $true; $v.InCellDropdown = $true
    $v.InputTitle = $title; $v.InputMessage = $msg; $v.ShowInput = $true
    $v.ErrorTitle = 'Not in the list'; $v.ErrorMessage = "Choose one of: $($list -replace ',', ', ')"; $v.ShowError = $true
  }
  Set-List 'K2:K298' $themes 'Blank = accept' $what
  Set-List 'L2:L298' "$themes,(none)" 'Blank = accept' "$what`n(none): no second theme"
  Set-List 'O2:O298' 'Europe,N. America,Other' 'Blank = accept' 'Europe, N. America or Other'
  $wb.SaveAs($Out, 51)
  $wb.Close($false)
} finally { $xl.Quit(); [void][Runtime.InteropServices.Marshal]::ReleaseComObject($xl) }
