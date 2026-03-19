install.packages("ggpubr")
install.packages("rstatix")

install.packages("ggplot2")
install.packages("gridExtra")

library(ggpubr)
library(rstatix)

library(ggplot2)
library(gridExtra)

head(iris)

#正規性の確認
qqnorm(iris$Sepal.Width ,ylab = "wid")
qqline(iris$Sepal.Width)

shapiro_test <- shapiro.test(t(iris$Sepal.Width))

vx=c(2.9, 3.0, 2.5, 2.6, 3.2, 3.2, 2.5)
vy=c(3.8, 2.7, 4.0, 2.4, 6.2, 5.4, 5.5)
vz=c(1.8, 2.4, 2.5, 2.2, 2.0, 3.1, 3.4)

friedman.test(y=matrix(c(vx,vy,vz),ncol=3))





library(data.table)
library(dplyr)
library(stringr)

# 関数を定義
process_RT <- function(subject) {
  
  # ファイルのパスを指定
  csvFiles <- list.files(path = paste0("./data/", subject), pattern = "*.csv", full.names = TRUE)
  
  AllData <- list()
  
  # CSVファイルを読み込み
  for (csvFile in csvFiles) {
    df <- fread(csvFile)
    AllData <- append(AllData, list(df))
  }
  
  cat("データセット数: ", length(AllData), "\n")
  
  # 各グループ用のリストを初期化
  control <- list()
  near <- list()
  far <- list()
  cellcon <- list()
  cellnear <- list()
  cellfar <- list()
  
  # 各データを処理
  for (data in AllData) {
    
    controlData <- data %>% filter(mode == 0)
    nearData <- data %>% filter(mode == 1)
    farData <- data %>% filter(mode == 2)
    cellconData <- data %>% filter(mode == 3)
    cellnearData <- data %>% filter(mode == 4)
    cellfarData <- data %>% filter(mode == 5)
    
    control <- append(control, list(functions$getRT(controlData)))
    near <- append(near, list(functions$getRT(nearData)))
    far <- append(far, list(functions$getRT(farData)))
    cellcon <- append(cellcon, list(functions$getRT(cellconData)))
    cellnear <- append(cellnear, list(functions$getRT(cellnearData)))
    cellfar <- append(cellfar, list(functions$getRT(cellfarData)))
  }
  
  cat("Control:", length(control), "\n")
  cat("Near:", length(near), "\n")
  cat("Far:", length(far), "\n")
  cat("Cellcon:", length(cellcon), "\n")
  cat("Cellnear:", length(cellnear), "\n")
  cat("Cellfar:", length(cellfar), "\n")
  
  # RTが欠損している値をカウント
  cat("ControlMiss:", sum(sapply(control, function(x) is.null(x$RT))), "\n")
  cat("NearMiss:", sum(sapply(near, function(x) is.null(x$RT))), "\n")
  cat("FarMiss:", sum(sapply(far, function(x) is.null(x$RT))), "\n")
  cat("CellconMiss:", sum(sapply(cellcon, function(x) is.null(x$RT))), "\n")
  cat("CellnearMiss:", sum(sapply(cellnear, function(x) is.null(x$RT))), "\n")
  cat("CellfarMiss:", sum(sapply(cellfar, function(x) is.null(x$RT))), "\n")
  
  # ディレクトリの作成
  processedDataDir <- paste0("./processedData/", subject)
  if (!dir.exists(processedDataDir)) {
    dir.create(processedDataDir, recursive = TRUE)
  }
  
  # メタデータのコピー
  file.copy(paste0("./data/", subject, "/meta.json"), paste0(processedDataDir, "/meta.json"))
  
  # 各データフレームをCSVに保存
  write.csv(data.frame(
    RT = sapply(control, function(x) x$RT),
    HDegree = sapply(control, function(x) x$HDegree),
    VDegree = sapply(control, function(x) x$VDegree),
    GazeValid = sapply(control, function(x) x$GazeValid)
  ), file = paste0(processedDataDir, "/controlRT.csv"), row.names = FALSE)
  
  write.csv(data.frame(
    RT = sapply(near, function(x) x$RT),
    HDegree = sapply(near, function(x) x$HDegree),
    VDegree = sapply(near, function(x) x$VDegree),
    GazeValid = sapply(near, function(x) x$GazeValid)
  ), file = paste0(processedDataDir, "/nearRT.csv"), row.names = FALSE)
  
  write.csv(data.frame(
    RT = sapply(far, function(x) x$RT),
    HDegree = sapply(far, function(x) x$HDegree),
    VDegree = sapply(far, function(x) x$VDegree),
    GazeValid = sapply(far, function(x) x$GazeValid)
  ), file = paste0(processedDataDir, "/farRT.csv"), row.names = FALSE)
  
  write.csv(data.frame(
    RT = sapply(cellcon, function(x) x$RT),
    HDegree = sapply(cellcon, function(x) x$HDegree),
    VDegree = sapply(cellcon, function(x) x$VDegree),
    GazeValid = sapply(cellcon, function(x) x$GazeValid)
  ), file = paste0(processedDataDir, "/cellconRT.csv"), row.names = FALSE)
  
  write.csv(data.frame(
    RT = sapply(cellnear, function(x) x$RT),
    HDegree = sapply(cellnear, function(x) x$HDegree),
    VDegree = sapply(cellnear, function(x) x$VDegree),
    GazeValid = sapply(cellnear, function(x) x$GazeValid)
  ), file = paste0(processedDataDir, "/cellnearRT.csv"), row.names = FALSE)
  
  write.csv(data.frame(
    RT = sapply(cellfar, function(x) x$RT),
    HDegree = sapply(cellfar, function(x) x$HDegree),
    VDegree = sapply(cellfar, function(x) x$VDegree),
    GazeValid = sapply(cellfar, function(x) x$GazeValid)
  ), file = paste0(processedDataDir, "/cellfarRT.csv"), row.names = FALSE)
}

# RT 関数を定義
process_RT <- function(subject) {
  process_RT("subject2-1")
}

# main 関数を定義
main <- function() {
  # 1被験者のデータを処理
  subject <- "subject2-1"
  process_RT(subject)
}

# スクリプトが実行されたときに main() を呼び出す
main()

##########################

##########################
getRT <- function(data) {
  initialIndex <- 2  # 初期インデックスは2（1番目のデータの次から開始）
  show <- FALSE
  totalShows <- 0
  returnData <- list()  # 空のリストを初期化
  wallOrNone <- 0
  fixation <- 0
  
  # データの反復処理
  for (index in 2:nrow(data)) {  # 最初のインデックスは2から開始
    row <- data[index, ]
    prev <- data[index - 1, ]
    time <- row$RealTime - data[initialIndex, ]$RealTime  # 時間差を計算
    
    if (prev$ShowStimulus == 0 && row$ShowStimulus == 1) {  # スティミュラス表示
      fixation <- 0
      wallOrNone <- 0
      oneSecondBeforeIndex <- index - 1
      
      # 1秒前のデータを取得
      for (i in index:1) {
        if (data[i, ]$RealTime < data[index, ]$RealTime - 1) {
          oneSecondBeforeIndex <- i
          break
        }
      }
      
      # 2秒後のデータを取得
      oneSecondAfterIndex <- index + 1
      for (i in index:nrow(data)) {
        if (data[i, ]$RealTime > data[index, ]$RealTime + 2) {
          oneSecondAfterIndex <- i
          break
        }
      }
      
      # 1秒前から3秒後までの視線データの集計
      for (i in oneSecondBeforeIndex:oneSecondAfterIndex) {
        if (data[i, ]$LookingObject == "Fixation" && data[i, ]$GazeRay_IsValid == 1) {
          fixation <- fixation + 1
        } else if (data[i, ]$GazeRay_IsValid == 1) {
          wallOrNone <- wallOrNone + 1
        }
      }
      
      totalShows <- totalShows + 1
      initialIndex <- index
      show <- TRUE
      
      # データをreturnDataに追加
      returnData <- append(returnData, list(list(
        RT = NA,  # 初期値はNA（後で計算される）
        HDegree = row$StimulusHorizontalDegree,
        VDegree = row$StimulusVerticalDegree,
        GazeValid = ifelse(fixation > wallOrNone, 1, 0)
      )))
    }
    
    # ボタンが押されたときに反応時間を計算
    if (show && ((prev$IsRightButtonPressed == 0 && row$IsRightButtonPressed == 1) ||
                 (prev$IsLeftButtonPressed == 0 && row$IsLeftButtonPressed == 1))) {
      if (time < 2.0 && time > 0.2) {
        returnData[[length(returnData)]][["RT"]] <- time  # 最後の要素にRTを設定
      }
      show <- FALSE
    }
  }
  
  return(returnData)
}

########################

########################
library(dplyr)


RT <-function(subject){
  #csvFiles <- list.files(path = paste0("./data/", subject), pattern = "\\.csv$", full.names = TRUE)
  
  # 空のリストを作成して、CSVデータを格納
  AllData <- list()
  
  # 各CSVファイルを読み込み、AllDataリストに格納
  #for(csvFile in csvFiles){
    #df <- read.csv(csvFile)
    #AllData <- append(AllData, list(df))
  } 
  #2-1のデータ
  data2-1-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/2.csv")
  data2-1-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/3.csv")
  data2-1-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/4.csv")
  data2-1-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/5.csv")
  data2-1-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/6.csv")
  data2-1-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/7.csv")
  data2-1-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/8.csv")
  data2-1-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/9.csv")
  data2-1-9 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/10.csv")
  
  #2-2のデータ
  data2-2-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-2/2.csv")
  data2-2-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-2/3.csv")
  data2-2-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-2/4.csv")
  data2-2-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-2/5.csv")
  data2-2-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-2/6.csv")
  
  #2-3のデータ
  data2-3-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/2.csv")
  data2-3-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/3.csv")
  data2-3-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/4.csv")
  data2-3-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/5.csv")
  data2-3-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/6.csv")
  data2-3-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/7.csv")
  data2-3-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/8.csv")
  data2-3-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-3/9.csv")
  
  #2-4のデータ
  data2-4-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/2.csv")
  data2-4-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/3.csv")
  data2-4-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/4.csv")
  data2-4-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/5.csv")
  data2-4-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/6.csv")
  data2-4-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/7.csv")
  data2-4-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/8.csv")
  data2-4-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-4/9.csv")
  
  #2-5のデータ
  data2-5-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-5/2.csv")
  data2-5-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-5/3.csv")
  data2-5-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-5/4.csv")
  data2-5-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-5/5.csv")
  data2-5-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-5/6.csv")
  
  #2-6のデータ
  data2-6-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/2.csv")
  data2-6-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/3.csv")
  data2-6-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/4.csv")
  data2-6-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/5.csv")
  data2-6-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/6.csv")
  data2-6-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/7.csv")
  data2-6-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/8.csv")
  data2-6-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/9.csv")
  data2-6-9 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-6/10.csv")
  
  #2-7のデータ
  data2-7-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-7/2.csv")
  data2-7-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-7/3.csv")
  data2-7-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-7/4.csv")
  data2-7-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-7/5.csv")
  data2-7-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-7/6.csv")
  data2-7-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-7/7.csv")
  
  #2-8のデータ
  data2-8-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-8/2.csv")
  data2-8-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-8/3.csv")
  data2-8-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-8/4.csv")
  data2-8-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-8/5.csv")
  data2-8-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-8/6.csv")
  data2-8-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-8/7.csv")
  
  #2-9のデータ
  data2-9-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/2.csv")
  data2-9-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/3.csv")
  data2-9-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/4.csv")
  data2-9-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/5.csv")
  data2-9-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/6.csv")
  data2-9-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/7.csv")
  data2-9-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/8.csv")
  data2-9-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-9/9.csv")
  
  #2-10のデータ
  data2-10-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-10/2.csv")
  data2-10-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-10/3.csv")
  data2-10-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-10/4.csv")
  data2-10-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-10/5.csv")
  data2-10-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-10/6.csv")
  data2-10-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-10/7.csv")
  
  #2-11のデータ
  data2-11-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/2.csv")
  data2-11-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/3.csv")
  data2-11-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/4.csv")
  data2-11-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/5.csv")
  data2-11-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/6.csv")
  data2-11-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/7.csv")
  data2-11-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/8.csv")
  data2-11-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-11/9.csv")

  #2-12のデータ
  data2-12-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/2.csv")
  data2-12-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/3.csv")
  data2-12-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/4.csv")
  data2-12-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/5.csv")
  data2-12-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/6.csv")
  data2-12-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/7.csv")
  data2-12-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/8.csv")
  data2-12-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/9.csv")
  data2-12-9 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/10.csv")
  data2-12-10 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-12/11.csv")
  
  #2-13のデータ
  data2-13-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/2.csv")
  data2-13-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/3.csv")
  data2-13-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/4.csv")
  data2-13-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/5.csv")
  data2-13-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/6.csv")
  data2-13-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/7.csv")
  data2-13-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/8.csv")
  data2-13-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-13/9.csv")
  
  #2-14のデータ
  data2-14-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/2.csv")
  data2-14-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/3.csv")
  data2-14-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/4.csv")
  data2-14-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/5.csv")
  data2-14-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/6.csv")
  data2-14-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/7.csv")
  data2-14-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/8.csv")
  data2-14-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/9.csv")
  data2-14-9 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-14/10.csv")
  
  #2-15のデータ
  data2-15-1 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/2.csv")
  data2-15-2 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/3.csv")
  data2-15-3 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/4.csv")
  data2-15-4 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/5.csv")
  data2-15-5 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/6.csv")
  data2-15-6 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/7.csv")
  data2-15-7 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/8.csv")
  data2-15-8 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/9.csv")
  data2-15-9 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/10.csv")
  data2-15-10 <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-15/11.csv")
  
  
  
  # AllDataの長さ（CSVファイルの数）を表示
  print(length(AllData))
  
  # 空のリストを作成  
  control <- list()
  near <- list()
  far <- list()
  cellcon <- list()
  cellnear <- list()
  cellfar <- list()
  
  for(data in AllData){
    # mode 別にデータをフィルタリング
    controlData <- subset(data, mode == 0)
    nearData <- subset(data, mode == 1)
    farData <- subset(data, mode == 2)
    cellconData <- subset(data, mode == 3)
    cellnearData <- subset(data, mode == 4)
    cellfarData <- subset(data, mode == 5)
    
    # 各データに対して functions$getRT を適用し、結果を追加
    control <- c(control, functions$getRT(controlData))
    near <- c(near, functions$getRT(nearData))
    far <- c(far, functions$getRT(farData))
    cellcon <- c(cellcon, functions$getRT(cellconData))
    cellnear <- c(cellnear, functions$getRT(cellnearData))
    cellfar <- c(cellfar, functions$getRT(cellfarData))
  }
  
  # 結果の長さを表示  
  cat("Control:", length(control), "\n")
  cat("Near:", length(near), "\n")
  cat("Far:", length(far), "\n")
  cat("Cellcon:", length(cellcon), "\n")
  cat("Cellnear:", length(cellnear), "\n")
  cat("Cellfar:", length(cellfar), "\n")
  
  # RT が NULL のものの数をカウント
  cat("ControlMiss:", sum(lapply(control, function(x) is.null(x$RT))), "\n")
  cat("NearMiss:", sum(lapply(near, function(x) is.null(x$RT))), "\n")
  cat("FarMiss:", sum(lapply(far, function(x) is.null(x$RT))), "\n")
  cat("CellconMiss:", sum(lapply(cellcon, function(x) is.null(x$RT))), "\n")
  cat("CellnearMiss:", sum(lapply(cellnear, function(x) is.null(x$RT))), "\n")
  cat("CellfarMiss:", sum(lapply(cellfar, function(x) is.null(x$RT))), "\n")
  
  # ディレクトリが存在しない場合は作成
  subject <- "subject2-1"  # 例：subjectの名前を適切に設定してください
  output_dir <- paste0("./processedData/", subject)
  
  if (!dir.exists(output_dir)) {
    dir.create(output_dir, recursive = TRUE)
  }  
  
  # meta.jsonのコピー
  file.copy(paste0("./data/", subject, "/meta.json"), paste0(output_dir, "/meta.json"))
  
  # データフレームを作成し、CSVに出力
  write.csv(
    data.frame(
      RT = sapply(control, function(x) x$RT),
      HDegree = sapply(control, function(x) x$HDegree),
      VDegree = sapply(control, function(x) x$VDegree),
      GazeValid = sapply(control, function(x) x$GazeValid)
    ),
    file = paste0(output_dir, "/controlRT.csv"),
    row.names = FALSE
  )
  
  write.csv(
    data.frame(
      RT = sapply(near, function(x) x$RT),
      HDegree = sapply(near, function(x) x$HDegree),
      VDegree = sapply(near, function(x) x$VDegree),
      GazeValid = sapply(near, function(x) x$GazeValid)
    ),
    file = paste0(output_dir, "/nearRT.csv"),
    row.names = FALSE
  )
  
  write.csv(
    data.frame(
      RT = sapply(far, function(x) x$RT),
      HDegree = sapply(far, function(x) x$HDegree),
      VDegree = sapply(far, function(x) x$VDegree),
      GazeValid = sapply(far, function(x) x$GazeValid)
    ),
    file = paste0(output_dir, "/farRT.csv"),
    row.names = FALSE
  )
  
  write.csv(
    data.frame(
      RT = sapply(cellcon, function(x) x$RT),
      HDegree = sapply(cellcon, function(x) x$HDegree),
      VDegree = sapply(cellcon, function(x) x$VDegree),
      GazeValid = sapply(cellcon, function(x) x$GazeValid)
    ),
    file = paste0(output_dir, "/cellconRT.csv"),
    row.names = FALSE
  )
  
  write.csv(
    data.frame(
      RT = sapply(cellnear, function(x) x$RT),
      HDegree = sapply(cellnear, function(x) x$HDegree),
      VDegree = sapply(cellnear, function(x) x$VDegree),
      GazeValid = sapply(cellnear, function(x) x$GazeValid)
    ),
    file = paste0(output_dir, "/cellnearRT.csv"),
    row.names = FALSE
  )
  
  write.csv(
    data.frame(
      RT = sapply(cellfar, function(x) x$RT),
      HDegree = sapply(cellfar, function(x) x$HDegree),
      VDegree = sapply(cellfar, function(x) x$VDegree),
      GazeValid = sapply(cellfar, function(x) x$GazeValid)
    ),
    file = paste0(output_dir, "/cellfarRT.csv"),
    row.names = FALSE
  )
}


main <- function() {
  # 1被験者のデータを処理
  subject <- "subject2-1"
  RT(subject)
  #data <- "subject2-1"
  #getRT(data)
}


main()

###############################
# 空のリストを作成  
control <- list()
near <- list()
far <- list()
cellcon <- list()
cellnear <- list()
cellfar <- list()
# controlがデータフレームの場合、RT列がNULLかどうかを確認
sum(is.null(control$RT))

# control の確認
str(control)

# 各要素の確認（listまたはdata.frameの場合）
sapply(control, function(x) "RT" %in% names(x))



csvFiles <- list.files(path = paste0("./data/", subject), pattern = "\\.csv$", full.names = TRUE)

# 空のリストを作成して、CSVデータを格納
AllData <- list()

# 各CSVファイルを読み込み、AllDataリストに格納
for(csvFile in csvFiles){
  df <-reader::read_csv(csvFile)
  AllData <- append(AllData, list(df))
} 

# AllDataの長さ（CSVファイルの数）を表示
print(length(AllData))

data <- read.csv("C:/Users/BMCSLab/Desktop/Experiment3/Experiment3_Analysis/data/subject2-1/2.csv")
AllData <- list()
AllData <- append(AllData, list(data))

# AllDataの長さ（CSVファイルの数）を表示
print(length(AllData))

