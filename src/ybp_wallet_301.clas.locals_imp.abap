CLASS lhc_yi_wallet_301 DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      create             FOR MODIFY IMPORTING entities FOR CREATE wallet,
      update             FOR MODIFY IMPORTING entities FOR UPDATE wallet,
      delete             FOR MODIFY IMPORTING keys     FOR DELETE wallet,
      read               FOR READ   IMPORTING keys     FOR READ wallet
                                    RESULT result,
      lock               FOR LOCK   IMPORTING keys     FOR LOCK wallet,
      get_authorizations FOR AUTHORIZATION
                         IMPORTING keys REQUEST requested_authorizations
                         FOR wallet RESULT result.
ENDCLASS.

CLASS lhc_yi_wallet_301 IMPLEMENTATION.

  METHOD create.
    DATA ls_wallet TYPE ycit_wallet_301.
    DATA lv_count  TYPE i.
    DATA lv_id     TYPE char10.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).

      IF <entity>-username IS INITIAL.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'User Name is mandatory.' )
        ) TO reported-wallet.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-wallet.
        CONTINUE.
      ENDIF.

      IF <entity>-email IS INITIAL.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Email is mandatory.' )
        ) TO reported-wallet.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-wallet.
        CONTINUE.
      ENDIF.

      IF <entity>-phone IS INITIAL.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Phone is mandatory.' )
        ) TO reported-wallet.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-wallet.
        CONTINUE.
      ENDIF.

      SELECT COUNT(*) FROM ycit_wallet_301 INTO @lv_count.
      lv_count = lv_count + 1.
      CLEAR lv_id.
      lv_id = lv_count.
      CONDENSE lv_id NO-GAPS.

      " Pad with zeros — makes ID like W001, W002
      lv_id = |W{ lv_count WIDTH = 3 ALIGN = RIGHT PAD = '0' }|.

      CLEAR ls_wallet.
      ls_wallet-client     = sy-mandt.
      ls_wallet-wallet_id  = lv_id.
      ls_wallet-user_name  = <entity>-username.
      ls_wallet-email      = <entity>-email.
      ls_wallet-phone      = <entity>-phone.
      ls_wallet-balance    = 0.
      ls_wallet-status     = 'Active'.
      ls_wallet-created_on = cl_abap_context_info=>get_system_date( ).

      MODIFY ycit_wallet_301 FROM @ls_wallet.

      APPEND VALUE #(
        %cid     = <entity>-%cid
        walletid = lv_id
      ) TO mapped-wallet.

    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      SELECT SINGLE *
        FROM ycit_wallet_301
        WHERE wallet_id = @<entity>-walletid
        INTO @DATA(ls_wallet).
      IF sy-subrc <> 0.
        APPEND VALUE #( walletid = <entity>-walletid ) TO failed-wallet.
        CONTINUE.
      ENDIF.
      IF <entity>-%control-username = if_abap_behv=>mk-on.
        ls_wallet-user_name = <entity>-username.
      ENDIF.
      IF <entity>-%control-email = if_abap_behv=>mk-on.
        ls_wallet-email = <entity>-email.
      ENDIF.
      IF <entity>-%control-phone = if_abap_behv=>mk-on.
        ls_wallet-phone = <entity>-phone.
      ENDIF.
      MODIFY ycit_wallet_301 FROM @ls_wallet.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      DELETE FROM ycit_wallet_301
        WHERE wallet_id = @<key>-walletid.
      IF sy-subrc <> 0.
        APPEND VALUE #( walletid = <key>-walletid ) TO failed-wallet.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      SELECT SINGLE *
        FROM ycit_wallet_301
        WHERE wallet_id = @<key>-walletid
        INTO @DATA(ls_wallet).
      IF sy-subrc = 0.
        APPEND VALUE #(
          walletid  = ls_wallet-wallet_id
          username  = ls_wallet-user_name
          email     = ls_wallet-email
          phone     = ls_wallet-phone
          balance   = ls_wallet-balance
          status    = ls_wallet-status
          createdon = ls_wallet-created_on
        ) TO result.
      ELSE.
        APPEND VALUE #( walletid = <key>-walletid ) TO failed-wallet.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      SELECT SINGLE wallet_id
        FROM ycit_wallet_301
        WHERE wallet_id = @<key>-walletid
        INTO @DATA(lv_id).
      IF sy-subrc <> 0.
        APPEND VALUE #( walletid = <key>-walletid ) TO failed-wallet.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD get_authorizations.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      APPEND VALUE #(
        %key    = <key>-%key
        %update = if_abap_behv=>auth-allowed
        %delete = if_abap_behv=>auth-allowed
      ) TO result.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
