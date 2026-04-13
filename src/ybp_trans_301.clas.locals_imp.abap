CLASS lhc_yi_trans_301 DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      create             FOR MODIFY IMPORTING entities FOR CREATE transaction,
      update             FOR MODIFY IMPORTING entities FOR UPDATE transaction,
      delete             FOR MODIFY IMPORTING keys     FOR DELETE transaction,
      read               FOR READ   IMPORTING keys     FOR READ transaction
                                    RESULT result,
      lock               FOR LOCK   IMPORTING keys     FOR LOCK transaction,
      get_authorizations FOR AUTHORIZATION
                         IMPORTING keys REQUEST requested_authorizations
                         FOR transaction RESULT result.
ENDCLASS.

CLASS lhc_yi_trans_301 IMPLEMENTATION.

  METHOD create.
    DATA ls_trans      TYPE ycit_trans_301.
    DATA ls_wallet     TYPE ycit_wallet_301.
    DATA lv_count      TYPE i.
    DATA lv_id         TYPE char10.
    DATA lv_wallet_key TYPE char10.

    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).

      IF <entity>-walletid IS INITIAL.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Wallet ID is mandatory.' )
        ) TO reported-transaction.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-transaction.
        CONTINUE.
      ENDIF.

      IF <entity>-transtype IS INITIAL.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Transaction Type is mandatory.' )
        ) TO reported-transaction.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-transaction.
        CONTINUE.
      ENDIF.

      IF <entity>-transtype <> 'Credit' AND
         <entity>-transtype <> 'Debit'.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Transaction Type must be Credit or Debit only.' )
        ) TO reported-transaction.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-transaction.
        CONTINUE.
      ENDIF.

      IF <entity>-amount <= 0.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Amount must be greater than 0.' )
        ) TO reported-transaction.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-transaction.
        CONTINUE.
      ENDIF.

      CLEAR lv_wallet_key.
      lv_wallet_key = <entity>-walletid.
      CONDENSE lv_wallet_key NO-GAPS.

      DATA lv_search TYPE char10.
      lv_search = lv_wallet_key.

      SELECT SINGLE *
        FROM ycit_wallet_301
        WHERE wallet_id = @lv_search
        INTO @ls_wallet.

      IF sy-subrc <> 0.
        " Try with numeric padding
        lv_search = |{ lv_wallet_key ALPHA = IN }|.
        SELECT SINGLE *
          FROM ycit_wallet_301
          WHERE wallet_id = @lv_search
          INTO @ls_wallet.
      ENDIF.
      IF sy-subrc <> 0.
        APPEND VALUE #(
          %cid = <entity>-%cid
          %msg = new_message_with_text(
                   severity = if_abap_behv_message=>severity-error
                   text     = 'Wallet ID does not exist.' )
        ) TO reported-transaction.
        APPEND VALUE #( %cid = <entity>-%cid ) TO failed-transaction.
        CONTINUE.
      ENDIF.

      IF <entity>-transtype = 'Debit'.
        IF ls_wallet-balance < <entity>-amount.
          APPEND VALUE #(
            %cid = <entity>-%cid
            %msg = new_message_with_text(
                     severity = if_abap_behv_message=>severity-error
                     text     = 'Insufficient wallet balance.' )
          ) TO reported-transaction.
          APPEND VALUE #( %cid = <entity>-%cid ) TO failed-transaction.
          CONTINUE.
        ENDIF.
      ENDIF.

      SELECT COUNT(*) FROM ycit_trans_301 INTO @lv_count.
      lv_count = lv_count + 1.
      CLEAR lv_id.
      lv_id = lv_count.
      CONDENSE lv_id NO-GAPS.

      IF <entity>-transtype = 'Credit'.
        ls_wallet-balance = ls_wallet-balance + <entity>-amount.
      ELSEIF <entity>-transtype = 'Debit'.
        ls_wallet-balance = ls_wallet-balance - <entity>-amount.
      ENDIF.

      MODIFY ycit_wallet_301 FROM @ls_wallet.

      CLEAR ls_trans.
      ls_trans-client      = sy-mandt.
      ls_trans-trans_id    = lv_id.
      ls_trans-wallet_id   = lv_wallet_key.
      ls_trans-trans_type  = <entity>-transtype.
      ls_trans-amount      = <entity>-amount.
      ls_trans-description = <entity>-description.
      ls_trans-trans_date  = cl_abap_context_info=>get_system_date( ).
      ls_trans-trans_time  = cl_abap_context_info=>get_system_time( ).
      ls_trans-status      = 'Success'.

      MODIFY ycit_trans_301 FROM @ls_trans.

      APPEND VALUE #(
        %cid    = <entity>-%cid
        transid = lv_id
      ) TO mapped-transaction.

    ENDLOOP.
  ENDMETHOD.

  METHOD update.
    LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      SELECT SINGLE *
        FROM ycit_trans_301
        WHERE trans_id = @<entity>-transid
        INTO @DATA(ls_trans).
      IF sy-subrc <> 0.
        APPEND VALUE #( transid = <entity>-transid ) TO failed-transaction.
        CONTINUE.
      ENDIF.
      IF <entity>-%control-description = if_abap_behv=>mk-on.
        ls_trans-description = <entity>-description.
      ENDIF.
      MODIFY ycit_trans_301 FROM @ls_trans.
    ENDLOOP.
  ENDMETHOD.

  METHOD delete.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      DELETE FROM ycit_trans_301
        WHERE trans_id = @<key>-transid.
      IF sy-subrc <> 0.
        APPEND VALUE #( transid = <key>-transid ) TO failed-transaction.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD read.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      SELECT SINGLE *
        FROM ycit_trans_301
        WHERE trans_id = @<key>-transid
        INTO @DATA(ls_trans).
      IF sy-subrc = 0.
        APPEND VALUE #(
          transid     = ls_trans-trans_id
          walletid    = ls_trans-wallet_id
          transtype   = ls_trans-trans_type
          amount      = ls_trans-amount
          description = ls_trans-description
          transdate   = ls_trans-trans_date
          transtime   = ls_trans-trans_time
          status      = ls_trans-status
        ) TO result.
      ELSE.
        APPEND VALUE #( transid = <key>-transid ) TO failed-transaction.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD lock.
    LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      SELECT SINGLE trans_id
        FROM ycit_trans_301
        WHERE trans_id = @<key>-transid
        INTO @DATA(lv_id).
      IF sy-subrc <> 0.
        APPEND VALUE #( transid = <key>-transid ) TO failed-transaction.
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
