# Converts the seven workbooks load_data.m reads to CSV, one file per worksheet, in the format of standins/xlsread.m.
# Usage: Rscript sheets_to_csv.R <folder of the workbooks> <output folder>
suppressPackageStartupMessages(library(readxl))
a <- commandArgs(TRUE); src <- a[1]; out <- a[2]
books <- c("Autor_Science_skillpremium.xls","skillratio_AA.xls","BLS_corporate_labor_share.xlsx","Equipment_Cummins_Violante.xls",
           "low_skill_wages_ely.xls","Fred_data_on_u.xls","Labor_productivity.xls")
# chart sheets, by workbook (sheet type read in the files; readxl does not report it)
charts <- list("BLS_corporate_labor_share.xlsx"="Chart1","Fred_data_on_u.xls"="Chart1")
q <- function(s) paste0('"', gsub('"','""',s,fixed=TRUE), '"')
cell <- function(z) {
  z <- z[[1]]
  if (is.null(z) || length(z)==0 || is.na(z)) return("")
  if (inherits(z,"POSIXct")) return(paste0("#D", format(as.numeric(z)/86400+25569, digits=17, scientific=FALSE)))
  if (is.numeric(z)) return(sprintf("%.17g", z))
  if (is.character(z)) return(q(z))
  stop("cell type not handled: ", class(z)[1])
}
for (b in books) {
  p <- file.path(src,b); idx <- character()
  for (s in excel_sheets(p)) {
    if (s %in% charts[[b]]) { idx <- c(idx, paste0(q(s),",chart")); cat(b,"|",s,"| chart, skipped\n"); next }
    x <- read_excel(p, s, range=cell_limits(c(1,1),c(NA,NA)), col_names=FALSE, col_types="list", .name_repair="minimal")
    idx <- c(idx, paste0(q(s),",worksheet"))
    L <- if (nrow(x)) vapply(seq_len(nrow(x)), function(i) paste(vapply(seq_along(x), function(j) cell(x[[j]][i]), ""), collapse=","), "") else character()
    writeLines(L, file.path(out, paste0(b,"__",s,".csv")), sep="\n", useBytes=TRUE)
    cat(b,"|",s,"|",nrow(x),"by",ncol(x),"\n")
  }
  writeLines(idx, file.path(out, paste0(b,"__index.csv")))
}
