#################################################################
#                                                               #
#             LEARNING ASYMMETRY (DUPALE) - EXP1.1              #
#                                                               #                                                                                         
#################################################################

#-----------------------#
#  DATA TASK WRANGLING  #
#-----------------------#

# Created on 2024-12-17 by YS
# Last modified on 2026-11-05 by YS


#-------------------------------------------------------------------------------
# LOADING NECESSARY PACKAGES
#-------------------------------------------------------------------------------
#----PACMAN PACKAGE
if (!require(pacman)) {
  install.packages("pacman")
  library(pacman)
}

#----LOAD PACKAGES
pacman::p_load(
  here,
  purrr,
  tidyverse
)


#-------------------------------------------------------------------------------
# PARAMETERS
#-------------------------------------------------------------------------------
# PILOT DATA
pilot = FALSE


#-------------------------------------------------------------------------------
# DIRECTORIES
#-------------------------------------------------------------------------------
dir.home <- here::here()
dir.code <- here::here("code", "wrangling")
if (pilot == TRUE){
  dir.sourcedata <- here::here("data", "derivatives", "pilot", "sourcedata")
  dir.data <- dir.sourcedata |> dirname()
} else {
  dir.sourcedata <- here::here("data", "sourcedata")
  dir.data <- here::here("data")
}
dir.phenotype <- here::here(dir.data, "phenotype")


#-------------------------------------------------------------------------------
# FILES
#-------------------------------------------------------------------------------
#----LIST FILES
filepaths.csv <- list.files(
  path = dir.sourcedata, 
  pattern = "*beh.csv",
  recursive = TRUE,
  full.names = TRUE
  )
files.csv <- list.files(
  path = dir.sourcedata, 
  pattern = "*beh.csv",
  recursive = TRUE,
  full.names = FALSE
)


#-------------------------------------------------------------------------------
# FUNCTIONS
#-------------------------------------------------------------------------------
#----CREATE OUTPUT FILE NAMES
generate_output_filename <- function(task_name, file_name) {
  gsub("_task-beh.csv", paste0("_task-", task_name, ".tsv"), file_name)
}
#-------------------------------------------------------------------------------
#----CHECK MISSING COLUMNS
check_misscols <- function(df, taskcols) {
  misscols <- taskcols[which(taskcols %in% colnames(df) == FALSE)]
  return(misscols)
}
#-------------------------------------------------------------------------------
#----TASK DATA WRANGLING
# PROBABILISTIC LEARNING TASK
wrangle_task_learn <- function(df) {
  
  # columns of interest
  task_cols <- c(
    "participant",
    "psychopyVersion", 
    "OS", 
    "frameRate",
    "casinoSelection.started",
    "phase", 
    "Stage1_Left", 
    "Stage1_Right", 
    "Stage1_Choice",
    "Stage2_Left", 
    "Stage2_Right", 
    "Stage2_Choice",
    "isPlaying", 
    "won",
    "current_balance",
    "mouse.time",
    "mouse2.time",
    "presentedSlot",
    "presentedSlot1", 
    "presentedSlot2",
    "selectedMachineWeight"
  )
  
  # task start and end time
  task_start <- dplyr::first(unique(na.omit(df$shakeOrderCasino.started)))
  task_end <- unique(na.omit(df$endTask.started))
  
  # casino condition
  casino0_devalued <- any(unique(df$casino0Weights) == "[0,0]")
  casino1_devalued <- any(unique(df$casino1Weights) == "[0,0]")
  
  # task evaluation + attention check
  task_diff <- unique(na.omit(df$surveyEvaluation.difficulty))
  task_engage <- unique(na.omit(df$surveyEvaluation.engage))
  task_imp <- unique(na.omit(df$surveyEvaluation.perfom))
  task_attcheck <- unique(na.omit(df$surveyEvaluation.atentionCheck))
  
  # data frame wrangling
  task_df <- df |>
    # select columns
    dplyr::select(any_of(task_cols)) |>
    # remove rows
    dplyr::filter(!is.na(phase)) |>
    # add variables
    dplyr::mutate(
      trial = row_number(),
      block = if_else(
        trial <= max(trial)/4, 
        1,
        if_else(
          trial <= 2*max(trial)/4,
          2,
          if_else(
            trial <= 3*max(trial)/4,
            3,
            4
          )
        )
      ),
      condition = case_when(
        presentedSlot == 0 & casino0_devalued ~ "devalued",
        presentedSlot == 1 & casino1_devalued ~ "devalued",
        TRUE ~ "valued"),
      stage1_out = if_else(isPlaying == 1, -0.1, 0),
      Stage1_Choice = stringr::str_to_lower(Stage1_Choice),
      Stage2_Left = stringr::str_remove(Stage2_Left, ".*_"),
      Stage2_Right = stringr::str_remove(Stage2_Right, ".*_"),
      stage2_outprob_left = as.numeric(Stage2_Left)/100,
      stage2_outprob_right = as.numeric(Stage2_Right)/100,
      Stage2_Choice = stringr::str_to_lower(Stage2_Choice),
      stage2_choice_optimal = if_else(
        (Stage2_Choice == "left" & stage2_outprob_left > stage2_outprob_right) |
          (Stage2_Choice == "right" & stage2_outprob_left < stage2_outprob_right),
        1,
        0
      ),
      task_difficulty = case_when(
        task_diff == "Very difficult" ~ 5,
        task_diff == "Difficult" ~ 4,
        task_diff == "Neither difficult nor easy" ~ 3,
        task_diff == "Easy" ~ 2,
        task_diff == "Very easy" ~ 1,
        .default = NA
      ),
      task_engagement = case_when(
        task_engage == "Not at all engaged" ~ 1,
        task_engage == "Not very engaged" ~ 2,
        task_engage == "Somewhat engaged" ~ 3,
        task_engage == "Very engaged" ~ 4,
        task_engage == "Extremely engaged" ~ 5,
        .default = NA
      ),
      task_importance = case_when(
        task_imp == "Not at all important" ~ 1,
        task_imp == "Not very important" ~ 2,
        task_imp == "Somewhat important" ~ 3,
        task_imp == "Very important" ~ 4,
        task_imp == "Extremely important" ~ 5,
        .default = NA
      ),
      task_attcheck_acc = if_else(task_attcheck == "Image 5", 1, 0),
      task_time = task_end - task_start
    ) |>
    # change stage 2 variables to NA when pass in stage 1
    dplyr::mutate(
      across(
        matches(
          "^(Stage2_|stage2_|presentedSlot1|presentedSlot2|selectedMachineWeight)"
        ), 
        ~ replace(.x, isPlaying == 0, NA)
      )
    ) |>
    # add trial-by-condition counter
    dplyr::group_by(condition) |>
    dplyr::mutate(
      trial_cond_count = row_number()
    ) |>
    dplyr::ungroup() |>
    # rename variables
    dplyr::rename(
      participant_id = participant,
      psychopsy_version = psychopyVersion,
      frame_rate = frameRate,
      onset = casinoSelection.started,
      stage1_enter = isPlaying,
      stage1_rt = mouse.time,
      stage2_rt = mouse2.time,
      stage2_slot_left = presentedSlot1,
      stage2_slot_right = presentedSlot2,
      stage2_slot_choice = selectedMachineWeight,
      stage2_out = won,
      casino_door = presentedSlot
    ) |>
    dplyr::rename_with(tolower) |>
    # relocate variables
    dplyr::relocate(
      c(onset,
        block, trial, trial_cond_count, 
        condition, phase,
        casino_door,
        stage1_left, stage1_right, 
        stage1_choice, stage1_enter,
        stage1_out,
        stage1_rt,
        stage2_left, stage2_right, 
        stage2_slot_left, stage2_slot_right, 
        stage2_choice, stage2_choice_optimal, stage2_slot_choice,
        stage2_outprob_left, stage2_outprob_right, stage2_out,
        stage2_rt), 
      .after = frame_rate)
  
  # check for missing columns
  missing_cols_list$task_learn <- check_misscols(task_df, task_cols)
  
  # return output df
  return(task_df)
}
#-------------------------------------------------------------------------------
# POST-LEARNING RELATIVE PREFERENCE TASK
wrangle_task_choice <- function(df) {
  
  # columns of interest
  task_cols <- c(
    "participant",
    "psychopyVersion", 
    "OS", 
    "frameRate",
    "slotNameLeft",
    "slotNameRight",
    "Option_Left", 
    "Option_Right",
    "Option_Choice", 
    "selectedSlot",
    "excludedSlot",
    "mouse3.time"
  )
  
  # task start and end time
  task_start <- unique(na.omit(df$getSurveyEval.started))
  task_end <- dplyr::last(unique(na.omit(df$routine.stopped)))
  
  # slot machines
  slot0 <- na.omit(unique(df$Slot_0))[1]
  slot1 <- na.omit(unique(df$Slot_1))[1]
  slot2 <- na.omit(unique(df$Slot_2))[1]
  slot3 <- na.omit(unique(df$Slot_3))[1]
  
  # data frame wrangling
  task_df <- df |>
    # select columns
    dplyr::select(any_of(task_cols)) |>
    # remove rows
    dplyr::filter(!is.na(Option_Left)) |>
    # add variables
    dplyr::mutate(
      trial = row_number(),
      # slotNameLeft = readr::parse_number(slotNameLeft),
      # slotNameRight = readr::parse_number(slotNameRight),
      # recode slot left and right
      slotNameLeft = case_when(
        (selectedSlot == 0 & Option_Choice == "Left" ) | (excludedSlot == 0 & Option_Choice == "Right") ~ 0,
        (selectedSlot == 1 & Option_Choice == "Left" ) | (excludedSlot == 1 & Option_Choice == "Right") ~ 1,
        (selectedSlot == 2 & Option_Choice == "Left" ) | (excludedSlot == 2 & Option_Choice == "Right") ~ 2,
        (selectedSlot == 3 & Option_Choice == "Left" ) | (excludedSlot == 3 & Option_Choice == "Right") ~ 3
      ),
      slotNameRight = case_when(
        (selectedSlot == 0 & Option_Choice == "Right" ) | (excludedSlot == 0 & Option_Choice == "Left") ~ 0,
        (selectedSlot == 1 & Option_Choice == "Right" ) | (excludedSlot == 1 & Option_Choice == "Left") ~ 1,
        (selectedSlot == 2 & Option_Choice == "Right" ) | (excludedSlot == 2 & Option_Choice == "Left") ~ 2,
        (selectedSlot == 3 & Option_Choice == "Right" ) | (excludedSlot == 3 & Option_Choice == "Left") ~ 3
      ),
      # recode option left and right
      Option_Left = case_when(
        (selectedSlot == 0 & Option_Choice == "Left" ) | (excludedSlot == 0 & Option_Choice == "Right") ~ slot0,
        (selectedSlot == 1 & Option_Choice == "Left" ) | (excludedSlot == 1 & Option_Choice == "Right") ~ slot1,
        (selectedSlot == 2 & Option_Choice == "Left" ) | (excludedSlot == 2 & Option_Choice == "Right") ~ slot2,
        (selectedSlot == 3 & Option_Choice == "Left" ) | (excludedSlot == 3 & Option_Choice == "Right") ~ slot3
      ),
      Option_Right = case_when(
        (selectedSlot == 0 & Option_Choice == "Right" ) | (excludedSlot == 0 & Option_Choice == "Left") ~ slot0,
        (selectedSlot == 1 & Option_Choice == "Right" ) | (excludedSlot == 1 & Option_Choice == "Left") ~ slot1,
        (selectedSlot == 2 & Option_Choice == "Right" ) | (excludedSlot == 2 & Option_Choice == "Left") ~ slot2,
        (selectedSlot == 3 & Option_Choice == "Right" ) | (excludedSlot == 3 & Option_Choice == "Left") ~ slot3
      ),
      # # recode option chosen
      # Option_Choice = case_when(
      #   selectedSlot == slotNameLeft ~ "Left",
      #   selectedSlot == slotNameRight ~ "Right"
      # ),
      option_chosen = if_else(Option_Choice == "Left", Option_Left, Option_Right),
      pair_type = paste0(pmin(Option_Left, Option_Right), "-", pmax(Option_Left, Option_Right)),
      Option_Choice = stringr::str_to_lower(Option_Choice),
      task_time = task_end - task_start
    ) |>
    # add pair_type counter
    dplyr::group_by(pair_type) |>
    dplyr::mutate(
      pair_count = row_number()
    ) |>
    dplyr::ungroup() |>
    # rename variables
    dplyr::rename(
      participant_id = participant,
      psychopsy_version = psychopyVersion,
      frame_rate = frameRate,
      slot_left = slotNameLeft,
      slot_right = slotNameRight,
      slot_choice = selectedSlot,
      slot_unchosen = excludedSlot,
      choice_rt = mouse3.time
    ) |>
    dplyr::rename_with(tolower) |>
    # relocate variables
    dplyr::relocate(
      c(trial, pair_count, pair_type,
        option_left, option_right, option_choice, option_chosen,
        slot_left, slot_right, slot_choice, slot_unchosen,
        choice_rt), 
      .after = frame_rate)
  
  # check for missing columns
  task_cols_check <- gsub("taskchoice_", "", task_cols)
  #task_choice_misscols <<- check_misscols(task_df, task_cols_check)
  missing_cols_list$choice <- check_misscols(task_df, task_cols_check)
  
  # return output df
  return(task_df)
}
#-------------------------------------------------------------------------------
# RATING TASK
wrangle_task_ratings <- function(df) {
  
  # columns of interest
  task_cols <- c(
    "participant",
    "psychopyVersion", 
    "OS", 
    "frameRate",
    "surveySlotEvaluation.Slot0_likely", 
    "surveySlotEvaluation.Slot0_pleasant",
    "surveySlotEvaluation.Slot1_likely", 
    "surveySlotEvaluation.Slot1_pleasant",
    "surveySlotEvaluation.Slot2_likely", 
    "surveySlotEvaluation.Slot2_pleasant",
    "surveySlotEvaluation.Slot3_likely", 
    "surveySlotEvaluation.Slot3_pleasant",
    "Slot_0", 
    "Slot_1", 
    "Slot_2", 
    "Slot_3"
  )
  
  # task start and end time
  task_start <- dplyr::last(unique(na.omit(df$routine.stopped)))
  task_end <- unique(na.omit(df$endText.started))
  
  # data frame wrangling
  rating_df <- df |>
    # select columns
    dplyr::select(any_of(task_cols)) |>
    # remove rows
    dplyr::filter(!is.na(surveySlotEvaluation.Slot0_likely)) |>
    # add slot information
    dplyr::mutate(
      Slot_0 = unique(na.omit(df$Slot_0)),
      Slot_1 = unique(na.omit(df$Slot_1)),
      Slot_2 = unique(na.omit(df$Slot_2)),
      Slot_3 = unique(na.omit(df$Slot_3))
    )
  
  # create new data frame
  task_df <- tibble::tibble(
    participant_id = rep(rating_df$participant, each = 4),
    psychopy_version = rep(rating_df$psychopyVersion, each = 4),
    frame_rate = rep(rating_df$frameRate, each = 4),
    slot = rep(0:3, each = 1),
    cue = c(
      rating_df$Slot_0,
      rating_df$Slot_1,
      rating_df$Slot_2,
      rating_df$Slot_3
    ),
    condition = c(
      rating_df$Slot_0,
      rating_df$Slot_1,
      rating_df$Slot_2,
      rating_df$Slot_3
    ),
    contingency = c(
      rating_df$surveySlotEvaluation.Slot0_likely,
      rating_df$surveySlotEvaluation.Slot1_likely,
      rating_df$surveySlotEvaluation.Slot2_likely,
      rating_df$surveySlotEvaluation.Slot3_likely
    ),
    pleasantness = c(
      rating_df$surveySlotEvaluation.Slot0_pleasant,
      rating_df$surveySlotEvaluation.Slot1_pleasant,
      rating_df$surveySlotEvaluation.Slot2_pleasant,
      rating_df$surveySlotEvaluation.Slot3_pleasant
    ),
    task_time = task_end - task_start
  ) |>
    tidyr::separate(
      condition,
      into = c("condition", "outprob"),
      sep = "_"
    ) |>
    dplyr::mutate(
      condition = if_else(condition == "val", "valued", "devalued")
    )
  
  # check for missing columns
  task_cols_check <- gsub("taskratings_", "", task_cols)
  #task_ratings_misscols <<- check_misscols(task_df, task_cols_check)
  missing_cols_list$ratings <- check_misscols(task_df, task_cols_check)
  
  # return output df
  return(task_df)
}
#-------------------------------------------------------------------------------
# QUESTIONNAIRES WRANGLING FUNCTION
wrangle_quest <- function(df) {
  
  if (!is.null(df$allQuestionnaires.attention1)){
    # questionnaire start and end time
    quest_start <- unique(na.omit(df$endText.stopped))
    quest_end <- ifelse(
      !is.null(df$endProlific.started),
      unique(na.omit(df$endProlific.started)),
      NA
    )
    
    # attention check
    if ("allQuestionnaires.attention1Word" %in% colnames(df) == FALSE) {
      df <- df |>
        dplyr::mutate(
          allQuestionnaires.attention1Word = NA_character_
        )
    }
    # data frame wrangling
    quest_df <- df |>
      # select columns
      dplyr::select(c(participant, starts_with("allQuestionnaires"))) |>
      # remove rows
      dplyr::filter(!is.na(allQuestionnaires.attention1)) |>
      # rename variables
      dplyr::rename(
        participant_id = participant,
        quest_attcheck = allQuestionnaires.attention1,
        quest_attcheck_word = allQuestionnaires.attention1Word
      ) |>
      dplyr::rename_with(
        ~ stringr::str_replace_all(
          stringr::str_to_lower(
            stringr::str_remove(
              .x, "^allQuestionnaires\\."
            )
          ),
          "\\.", "_"
        )
      ) |>
      dplyr::rename_with(
        ~ stringr::str_replace_all(
          .x,
          "(\\d+)$",
          function(x) stringr::str_pad(x, 2, pad = "0")
        )
      ) |>
      dplyr::mutate(
        quest_attcheck = readr::parse_number(quest_attcheck),
        quest_attcheck_word = gsub('["\']', '', quest_attcheck_word),
        quest_attcheck_acc = if_else(quest_attcheck == 7 & tolower(quest_attcheck_word) == "information", 1, 0),
        quest_time = quest_end - quest_start,
        across(where(is.numeric), ~ na_if(.x, -99))
      )
    
    
    # convert all columns except participant_id to double
    quest_df <- quest_df |>
      mutate(across(-participant_id, ~ as.double(.x)))
    
    # return output df
    return(quest_df)
  }
}
#-------------------------------------------------------------------------------
# GENERAL TASK WRANGLING FUNCTION
wrangle_task <- function(df, participant_df, file_name, task_name) {
  
  # output file & directory
  file_out <- generate_output_filename(task_name, file_name)
  file_out_dir <- file.path(dir.data, file_out)
  
  # create file
  if ((!file.exists(file_out_dir)) |
      (any(participant_df$task_data[participant_df$participant_id == sub_id] == 0)) |
      (any(participant_df$quest_data[participant_df$participant_id == sub_id] == 0))) {
    
    # process tasks
    task_df <- switch(
      task_name,
      # probabilistic learning task
      learn = wrangle_task_learn(df),
      # post-learning choice task
      choice = wrangle_task_choice(df),
      # rating task
      ratings = wrangle_task_ratings(df),
    )
    
    # save data
    readr::write_tsv(
      task_df, 
      file = file_out_dir,
      na = "n/a"
    )
  }
}

#-------------------------------------------------------------------------------
# PREPARE INDIVIDUAL DATA FILES FOR EACH TASK
#-------------------------------------------------------------------------------
#----TASKS PROCESSING
for (i in 1:length(filepaths.csv)) {
  
  # IMPORT DATA
  df <- readr::read_csv(
    filepaths.csv[i], 
    guess_max = 2000, 
    na = "n/a",
    show_col_types = FALSE
  )
  
  # PARTICIPANT ID, SESSION ID, AND RUN ID
  sub_id <- unique(df$participant)
  ses_id <- "ses-01"
  message(
    paste0(
      "**********PARTICIPANT: ", sub_id,
      "; SESSION: ", ses_id, "**********"
    )
  )
  
  # PREPARE OUTPUT DATA
  # make output directory
  dir.out <- dirname(gsub("sourcedata/", "", filepaths.csv[i]))
  dir.create(dir.out, recursive = TRUE)
  
  # phenotype directory
  if (dir.exists(dir.phenotype) == FALSE) {
    dir.create(dir.phenotype, recursive = TRUE)
  }
  
  # initiate missing columns list
  missing_cols_list <- list()
  
  # PARTICIPANTS FILE
  filepath.participant <- list.files(
    path = dir.data, 
    pattern = "participants.tsv",
    recursive = FALSE,
    full.names = TRUE
  )
  file.participant <- list.files(
    path = dir.data, 
    pattern = "participants.tsv",
    recursive = FALSE,
    full.names = FALSE
  )
  participant_filepath <- file.path(dir.data, "participants.tsv")
    
  # load or create participants data frame
  if (length(file.participant) == 0){
    participant_df <- data.frame(
      participant_id = character(),
      age = double(),
      sex = character(),
      gender = character(),
      task_data = double(),
      quest_data = double(),
      task_attcheck_acc = double(),
      quest_attcheck_acc = double(),
      task_learn_time = double(),
      task_choice_time = double(),
      task_rating_time = double(),
      quest_time = double()
    )
  } else {
    participant_df <- readr::read_tsv(
      participant_filepath,
      col_types = list(
        participant_id = col_character(),
        age = col_double(),
        sex = col_character(),
        gender = col_character(),
        task_data = col_double(),
        quest_data = col_double(),
        task_attcheck_acc = col_double(),
        quest_attcheck_acc = col_double(),
        task_choice_time = col_double(),
        task_rating_time = col_double(),
        quest_time = col_double()
      ),
      show_col_types = FALSE
    )
  }
  
  # TASK WRANGLING & PROCESSING
  # tasks
  tasks <- c("learn", "choice", "ratings")
  purrr::walk(tasks, ~wrangle_task(df, participant_df, files.csv[i], .x))
  # questionnaires
  quest_df <- wrangle_quest(df)
  if (!is.null(quest_df)){
    quest_df <- quest_df |>
      dplyr::mutate(
        across(quest_attcheck_word, as.character)
      )
  }
  
  # PARTICIPANT DATAFRAME
  # select columns of interest (demographics)
  demo_cols <- c(
    "participant",
    "surveyStart.question3", 
    "surveyStart.question2", 
    "surveyStart.genderIdentification"
  )
  
  # check if data exist
  task_data <- dplyr::if_else(
    "endTask.started" %in% colnames(df),
    1,
    0
  )
  quest_data <- dplyr::if_else(
    "allQuestionnaires.attention1" %in% colnames(df),
    1,
    0
  )
  
  # data frame wrangling
  demo_df <- df |>
    dplyr::select(any_of(demo_cols)) |>
    dplyr::filter(!is.na(surveyStart.question3)) |>
    dplyr::rename(
      participant_id = participant,
      age = surveyStart.question3,
      sex = surveyStart.question2,
      gender = surveyStart.genderIdentification,
    ) |>
    dplyr::mutate(
      sex = stringr::str_to_lower(sex),
      gender = stringr::str_to_lower(gender),
      gender = stringr::str_remove_all(gender, "[\\[\\]\"]"),
      task_attcheck_acc = if_else(
        unique(na.omit(df$surveyEvaluation.atentionCheck)) == "Image 5", 1, 0
      ),
      quest_attcheck_acc = quest_df$quest_attcheck_acc,
      task_learn_time = unique(na.omit(df$endTask.started)) - dplyr::first(unique(na.omit(df$shakeOrderCasino.started))),
      task_choice_time = dplyr::last(unique(na.omit(df$routine.stopped))) - unique(na.omit(df$getSurveyEval.started)),
      task_rating_time = unique(na.omit(df$endText.started)) - dplyr::last(unique(na.omit(df$routine.stopped))),
      quest_time = ifelse(
        !is.null(df$endProlific.started),
        unique(na.omit(df$endProlific.started)) - unique(na.omit(df$endText.stopped)),
        NA
      )
    )
  
  # ADD MISSING COLUMNS
  missing_cols <- demo_cols[!demo_cols %in% names(demo_df)]
  
  if (length(missing_cols) > 0) {
    empty_cols <- purrr::map_dfr(
      missing_cols,
      ~ tibble( !! .x := logical() )
    )
    demo_df <- dplyr::bind_rows(demo_df, empty_cols)
  }
  
  # ADD ROW TO PARTICIPANTS FILE
  if (!any(participant_df == sub_id, na.rm = TRUE)){
    participant_df <- participant_df |>
      tibble::add_row(
        participant_id = demo_df$participant_id,
        age = demo_df$age,
        sex = demo_df$sex,
        gender = demo_df$gender,
        task_data = task_data,
        quest_data = quest_data,
        task_attcheck_acc = demo_df$task_attcheck_acc,
        quest_attcheck_acc = demo_df$quest_attcheck_acc,
        task_learn_time = demo_df$task_learn_time,
        task_choice_time = demo_df$task_choice_time,
        task_rating_time = demo_df$task_rating_time,
        quest_time = demo_df$quest_time
      )
    
    # SAVE PARTICIPANTS FILE
    readr::write_tsv(
      participant_df, 
      file = participant_filepath,
      na = "n/a"
    )
    
    # CHANGE TASK AND/OR QUESTIONNAIRE DATA IF INITIALLY MISSING
  } else if ((any(participant_df$task_data[participant_df$participant_id == sub_id] == 0))|
             any(participant_df$quest_data[participant_df$participant_id == sub_id] == 0) &
             !is.null(quest_df)){
    # task and questionnaire data
    participant_df$task_data[participant_df$participant_id == sub_id] <- task_data
    participant_df$quest_data[participant_df$participant_id == sub_id] <- quest_data
    # task and questionnaire attention checks
    participant_df$task_attcheck_acc[participant_df$participant_id == sub_id] <- demo_df$task_attcheck_acc
    participant_df$quest_attcheck_acc[participant_df$participant_id == sub_id] <- demo_df$quest_attcheck_acc
    # task and questionnaire time
    participant_df$task_learn_time[participant_df$participant_id == sub_id] <- demo_df$task_learn_time
    participant_df$task_choice_time[participant_df$participant_id == sub_id] <- demo_df$task_choice_time
    participant_df$task_rating_time[participant_df$participant_id == sub_id] <- demo_df$task_rating_time
    participant_df$quest_time[participant_df$participant_id == sub_id] <- demo_df$quest_time
    
    # SAVE PARTICIPANTS FILE
    readr::write_tsv(
      participant_df, 
      file = participant_filepath,
      na = "n/a"
    )
  }
  
  # QUESTIONNAIRES FILE
  if (!is.null(quest_df)) {
    filepath.quest <- list.files(
      path = dir.phenotype, 
      pattern = "phenotype.tsv",
      recursive = FALSE,
      full.names = TRUE
    )
    file.quest <- list.files(
      path = dir.phenotype, 
      pattern = "phenotype.tsv",
      recursive = FALSE,
      full.names = FALSE
    )
    
    # load questionnaires data frame + add rows
    if (any(file.exists(filepath.quest))) {
      # load df
      df_quest <- readr::read_tsv(
        filepath.quest,
        na = "n/a",
        show_col_types = FALSE
        )
      
      # filter out questionnaires data that already exist in df_quest
      quest_df_filter <- dplyr::anti_join(
        quest_df,
        df_quest,
        by = "participant_id"
      )
      
      # bind rows
      quest_df <- dplyr::bind_rows(
        df_quest,
        quest_df_filter
      )
    }
    
    # SAVE QUESTIONNAIRES FILE
    quest_filepath <- here::here(dir.phenotype, "phenotype.tsv")
    readr::write_tsv(
      quest_df, 
      file = quest_filepath,
      na = "n/a"
    )
  }
  
  # OUTPUT LOG FILE IF MISSING COLUMNS
  if ((length(missing_cols_list$infolearn)!=0) | (length(missing_cols_list$choice)!=0) |
      (length(missing_cols_list$infolearn$contingency)!=0) | (length(missing_cols_list$ratings)!=0)) {
    
    # create output logfile
    logfile <- gsub("_task-beh.csv", "_log.txt", filepaths.csv[i])
    
    # write logfile
    cat(c(paste0("task_learn_misscols: ", missing_cols_list$infolearn, "\n"),
          paste0("task_choice_misscols: ", missing_cols_list$choice, "\n"),
          paste0("task_ratings_misscols: ", missing_cols_list$ratings, "\n")),
        file = logfile)
  }
}
#-------------------------------------------------------------------------------