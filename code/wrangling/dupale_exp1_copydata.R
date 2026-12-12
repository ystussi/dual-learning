#################################################################
#                                                               #
#             LEARNING ASYMMETRY (DUPALE) - EXP1.1              #
#                                                               #                                                                                         
#################################################################

#-----------------------------------------------------#
#  MOVE PAVLOVIA DATA TO SOURCEDATA + BIDS FORMATING  #
#-----------------------------------------------------#

# Created on 2024-12-17 by YS
# Last modified on 2026-11-05 by YS


#-------------------------------------------------------------------------------
# LOADING NECESSARY PACKAGES
#-------------------------------------------------------------------------------
#----PACMAN PACKAGE
if(!require(pacman)){
  install.packages("pacman")
  library(pacman)}

#----LOAD PACKAGES
pacman::p_load(
  here,
  tidyverse,
  stringdist,
  digest
)


#-------------------------------------------------------------------------------
# PARAMETERS
#-------------------------------------------------------------------------------
# PILOT DATA
pilot = FALSE

# ANONYMIZE PARTICIPANT_ID
anonymize_id = TRUE


#-------------------------------------------------------------------------------
# DIRECTORIES
#-------------------------------------------------------------------------------
dir.home <- here::here()
dir.code <- here::here("code")
dir.data <- file.path(
  here::here() |> dirname() |> dirname() |> dirname(), 
  "exp1", "git_pavlovia", "dupale", "data"
)
if (pilot == TRUE){
  dir.sourcedata <- here::here("data", "derivatives", "pilot", "sourcedata")
  dir.rawdata <- dir.sourcedata |> dirname()
} else {
  dir.sourcedata <- here::here("data", "sourcedata")
  dir.rawdata <- here::here("data")
}


#-------------------------------------------------------------------------------
# FILES
#-------------------------------------------------------------------------------
#----LIST DATA FILES
files.csv <- list.files(
  path = dir.data,
  pattern = "*.csv",
  full.names = TRUE
)

#----LIST PARTICIPANTS FILE
file.participant <- list.files(
  path = dir.rawdata,
  pattern = "participants.tsv",
  full.names = TRUE
)
# load file if exists
if (file.exists(file.participant)){
  df.participant <- readr::read_tsv(file.participant)
}


#-------------------------------------------------------------------------------
# CREATE BIDS DATA STRUCTURE FOR EACH PARTICIPANT AND MOVE COMPLETE DATA FILES
# TO SOURCEDATA FOLDER
#-------------------------------------------------------------------------------
for (i in 1:length(files.csv)){
  
  #----IMPORT DATA FILE
  df <- readr::read_csv(
    files.csv[i], 
    guess_max = 2000
  )
  
  # check if participant id is in the data file
  if ("participant" %in% colnames(df)){
    
    #----PARTICIPANT ID, SESSION ID, AND RUN ID
    # anonymize id
    if (anonymize_id == TRUE) {
      anonym_id <- digest::digest(
        object = tolower(unique(df$participant[!is.na(df$participant)])),
        algo = "md5"
      )
      anonym_id <- substr(anonym_id, 1, 10)
    } else {
      anonym_id <- unique(df$participant[!is.na(df$participant)])
    }
    # sub + ses id
    sub_id <- paste0("sub-", anonym_id)
    ses_id <- "ses-01"
    # run_id <- "run-01"
    print(
      paste0(
        "**********PARTICIPANT: ", sub_id,
        "; SESSION: ", ses_id
      )
    )#,
    #"; RUN: ", run_id, "**********"))
    
    
    #----REMOVE+RENAME COLUMNS
    df <- df |>
      dplyr::relocate(participant) |>
      dplyr::mutate(participant = sub_id)
    
    
    # check if data collection was complete
    if (any(!is.null(tail(df$endText.started, n=1)))){
      
      #----MAKE DIRECTORIES
      # participant (sub) directory
      dir.sub <- file.path(dir.sourcedata, sub_id)
      
      # session (ses) directory
      dir.ses <- file.path(dir.sub, ses_id)
      
      # behavior (beh) directory
      dir.beh <- file.path(dir.ses, "beh")
      
      # check if directory already exists
      if (dir.exists(dir.beh) == TRUE){
        
        # list file
        file_beh.csv <- list.files(
          path = dir.beh,
          pattern = "*.csv",
          full.names = TRUE
        )
        
        # load file as dataframe
        df_beh <- readr::read_csv(file_beh.csv)
      }
      
      # create directories
      dir.create(dir.beh, recursive = TRUE)
      
      
      #----WRITE FILE TO SOURCEDATA
      file.out <- file.path(
        dir.beh, 
        paste0(
          sub_id, "_", 
          ses_id, #"_", 
          #run_id, 
          "_task-beh.csv"
        )
      )
      if ((!file.exists(file.out)) | 
          # (any(df.participant$task_data[df.participant$participant_id == sub_id] == 0)) |
          (any(df.participant$quest_data[df.participant$participant_id == sub_id] == 0))){
        readr::write_csv(
          df, 
          file.out,
          na = "n/a"
        )
      }
    }
  }
}
#-------------------------------------------------------------------------------