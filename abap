*&---------------------------------------------------------------------*
*& Include          ZRE_22_INTERFACE_PED_TOP
*&---------------------------------------------------------------------*
CONSTANTS: c_classe TYPE symsgid VALUE 'ZCM22_MAR26'.

"Estrutura para a leitura do arquivo"
TYPES: BEGIN OF ty_raw,
         linha TYPE string,
       END OF ty_raw.

"Estrutura os dados do arquivo TXT"
TYPES: BEGIN OF ty_header,
         identificador TYPE char1,
         agrupador     TYPE char4,
         purch_org     TYPE ekorg,
         pur_group     TYPE ekgrp,
         comp_code     TYPE bukrs,
         vendor        TYPE lifnr,
         doc_type      TYPE esart,
         currency      TYPE waers,
         ref_1         TYPE xblnr,
       END OF ty_header,

BEGIN OF ty_item,
         identificador TYPE char1,
         agrupador     TYPE char4,
         po_item       TYPE ebelp,
         material      TYPE matnr,
         plant         TYPE werks_d,
         quantity      TYPE menge_d,
         po_unit       TYPE meins,
         net_price     TYPE netpr,
       END OF ty_item,

MAIN
*&---------------------------------------------------------------------*
*& Report Z_22_INTERFACE_PED
*&---------------------------------------------------------------------*
*&
*&---------------------------------------------------------------------*
REPORT z_22_interface_ped.

INCLUDE: zre_22_interface_ped_top IF FOUND,
         zre_22_interface_ped_sel IF FOUND,
         zre_22_interface_ped_f01 IF FOUND.

START-OF-SELECTION.
  PERFORM f_iniciar_log.
  PERFORM f_selecionar_arquivo.
  PERFORM f_ler_arquivo.

TOP
BEGIN OF ty_frete,
         identificador TYPE char1,
         agrupador     TYPE char4,
         ext_cond      TYPE char1,
         itm_number    TYPE ebelp,
         cond_value    TYPE kwert,
       END OF ty_frete.

"Tabelas internas e work areas"
DATA: gt_raw    TYPE TABLE OF ty_raw,
      gt_header TYPE TABLE OF ty_header,
      gs_header TYPE ty_header,
      gt_item   TYPE TABLE OF ty_item,
      gs_item   TYPE ty_item,
      gt_frete  TYPE TABLE OF ty_frete,
      gs_frete  TYPE ty_frete.

" Variareis para o loh_handler"
DATA: gv_log_handle TYPE balloghndl,
      gv_msg_dummy  TYPE string.

SEL
*&---------------------------------------------------------------------*
*& Include          ZRE_22_INTERFACE_PED_SEL
*&---------------------------------------------------------------------*
PARAMETERS: p_arq TYPE string OBLIGATORY.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_arq.
  PERFORM f_selecionar_arquivo.

F01
*&---------------------------------------------------------------------*
*& Include          ZRE_22_INTERFACE_PED_F01
*&---------------------------------------------------------------------*
*&---------------------------------------------------------------------*
*& Form f_iniciar_log
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_iniciar_log.

  DATA: ls_log TYPE bal_s_log.

  ls_log-object    = 'ZACADEMIA'.
  ls_log-subobject = '22_CASE'.
  ls_log-extnumber = sy-cprog.
  ls_log-aldate    = sy-datum.
  ls_log-altime    = sy-uzeit.
  ls_log-aluser    = sy-uname.
  ls_log-alprog    = sy-repid.
  ls_log-altcode   = sy-tcode.
  
  CALL FUNCTION 'BAL_LOG_CREATE'
    EXPORTING
      i_s_log                      = ls_log
   IMPORTING
     E_LOG_HANDLE                  = gv_log_handle
   EXCEPTIONS
     OTHERS                        = 2
            .
  IF sy-subrc <> 0.
    MESSAGE 'Erro ao inicializar Log de processamento' TYPE 'E'.
    STOP.
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form selecionar_arquivo
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_selecionar_arquivo.
  DATA: lt_arquivo TYPE filetable,
        ls_arquivo TYPE file_table,
        lv_rc      TYPE i.
  "Funcao para visualizar os arquivos"
  CALL METHOD cl_gui_frontend_services=>file_open_dialog
    EXPORTING
      window_title            = 'Selecione o arquivo'
      file_filter             = 'Arquivos de Texto (*.txt)|*.txt|Todos os arquivos (*.*)|*.*'
    CHANGING
      file_table              = lt_arquivo
      rc                      = lv_rc
    EXCEPTIONS
      file_open_dialog_failed = 1
      cntl_error              = 2
      error_no_gui            = 3
      not_supported_by_gui    = 4
      OTHERS                  = 5.
  .
  IF sy-subrc = 0.
    MESSAGE s002(zcm22_mar26).
  ELSE.
    MESSAGE e003(zcm22_mar26).
  ENDIF.
ENDFORM.
*&---------------------------------------------------------------------*
*& Form f_ler_arquivo
*&---------------------------------------------------------------------*
*& text
*&---------------------------------------------------------------------*
*& -->  p1        text
*& <--  p2        text
*&---------------------------------------------------------------------*
FORM f_ler_arquivo.

  REFRESH gt_raw.
  "Funcao para ler o arquivo"
  CALL FUNCTION 'GUI_UPLOAD'
    EXPORTING
      filename        = p_arq
      filetype        = 'ASC'
    TABLES
      data_tab        = gt_raw
    EXCEPTIONS
      file_open_error = 1
      OTHERS          = 17.

  IF sy-subrc <> 0.
    MESSAGE e003(zcm22_mar26).
    STOP.
  ELSE.
    MESSAGE e002(zcm22_mar26).
  ENDIF.
ENDFORM.
