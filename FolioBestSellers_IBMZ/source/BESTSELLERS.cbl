       IDENTIFICATION DIVISION.
       PROGRAM-ID. BESTSELLERS.

       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BOOK-MASTER-FILE ASSIGN TO BOOKMF
               ORGANIZATION IS SEQUENTIAL.
           SELECT BOOK-SALES-FILE ASSIGN TO BOOKSALE
               ORGANIZATION IS SEQUENTIAL.
           SELECT REPORT-FILE ASSIGN TO BSREPORT
               ORGANIZATION IS SEQUENTIAL.
                      SELECT SORT-WORK-FILE ASSIGN TO SORTWK.

       DATA DIVISION.
       FILE SECTION.

       FD  BOOK-MASTER-FILE.
       01  BOOK-MASTER-RECORD.
           05 BM-BOOK-NUMBER       PIC X(5).
           05 BM-BOOK-TITLE        PIC X(25).
           05 BM-AUTHOR-NAME       PIC X(25).
           05 FILLER               PIC X(115).

       FD  BOOK-SALES-FILE.
       01  BOOK-SALES-RECORD.
           05 BS-BOOK-NUMBER       PIC X(5).
           05 BS-COPIES            PIC 9(2).
           05 BS-SALE-STATUS       PIC X.
           05 FILLER               PIC X(72).

       FD  REPORT-FILE.
       01  REPORT-RECORD           PIC X(132).

       SD  SORT-WORK-FILE.
       01  SORT-RECORD.
           05 SW-BOOK-NUMBER       PIC X(5).
           05 SW-COPIES            PIC 9(2).
           05 FILLER               PIC X.

       WORKING-STORAGE SECTION.
       01  WS-SORT-EOF             PIC X VALUE "N".
       01  WS-MASTER-EOF           PIC X VALUE "N".
       01  WS-CURRENT-BOOK         PIC X(5).
       01  WS-BOOK-TOTAL           PIC 9(7) VALUE ZERO.
       01  WS-ENTRY-COUNT          PIC 99 VALUE ZERO.
       01  WS-POSITION             PIC 99 VALUE ZERO.
       01  WS-SOURCE-INDEX         PIC 99 VALUE ZERO.
       01  WS-DEST-INDEX           PIC 99 VALUE ZERO.
       01  WS-RANK                 PIC 99 VALUE ZERO.
       01  WS-PRINT-SALES          PIC Z,ZZZ,ZZ9.

       01  WS-TOP-TEN.
           05 WS-TOP-ENTRY OCCURS 10 TIMES.
              10 WS-TOP-BOOK       PIC X(5).
              10 WS-TOP-TITLE      PIC X(25).
              10 WS-TOP-AUTHOR     PIC X(25).
              10 WS-TOP-SALES      PIC 9(7).

       01  WS-HEADING-1            PIC X(132)
           VALUE "                 FOLIO SOCIETY BEST SELLERS LIST".
       01  WS-HEADING-2            PIC X(132)
           VALUE "                 ---------------------------------".
       01  WS-HEADING-3.
           05 FILLER               PIC X(43)
              VALUE " RANK  BOOK NO.  BOOK TITLE                ".
           05 FILLER               PIC X(36)
              VALUE " AUTHOR NAME                 SALES  ".
       01  WS-FOOTING              PIC X(132)
           VALUE "                        *** END OF REPORT ***".

       PROCEDURE DIVISION.
       MAIN.
           SORT SORT-WORK-FILE
               ON ASCENDING KEY SW-BOOK-NUMBER
               INPUT PROCEDURE IS SELECT-NORMAL-SALES
               OUTPUT PROCEDURE IS BUILD-AND-PRINT-REPORT
           GOBACK.

       SELECT-NORMAL-SALES.
           OPEN INPUT BOOK-SALES-FILE
           READ BOOK-SALES-FILE
               AT END MOVE "Y" TO WS-SORT-EOF
           END-READ

           PERFORM UNTIL WS-SORT-EOF = "Y"
               IF BS-SALE-STATUS = "N"
                   RELEASE SORT-RECORD FROM BOOK-SALES-RECORD
               END-IF
               READ BOOK-SALES-FILE
                   AT END MOVE "Y" TO WS-SORT-EOF
               END-READ
           END-PERFORM

           CLOSE BOOK-SALES-FILE.

       BUILD-AND-PRINT-REPORT.
           MOVE "N" TO WS-SORT-EOF
           MOVE "N" TO WS-MASTER-EOF
           MOVE ZERO TO WS-ENTRY-COUNT
           INITIALIZE WS-TOP-TEN

           OPEN INPUT BOOK-MASTER-FILE
           OPEN OUTPUT REPORT-FILE

           WRITE REPORT-RECORD FROM WS-HEADING-1
           WRITE REPORT-RECORD FROM WS-HEADING-2
           MOVE SPACES TO REPORT-RECORD
           WRITE REPORT-RECORD
           WRITE REPORT-RECORD FROM WS-HEADING-3
           MOVE SPACES TO REPORT-RECORD
           WRITE REPORT-RECORD

           READ BOOK-MASTER-FILE
               AT END MOVE "Y" TO WS-MASTER-EOF
           END-READ

           RETURN SORT-WORK-FILE
               AT END MOVE "Y" TO WS-SORT-EOF
           END-RETURN

           PERFORM UNTIL WS-SORT-EOF = "Y"
               MOVE SW-BOOK-NUMBER TO WS-CURRENT-BOOK
               MOVE ZERO TO WS-BOOK-TOTAL

               PERFORM UNTIL WS-SORT-EOF = "Y"
                   OR SW-BOOK-NUMBER NOT = WS-CURRENT-BOOK
                   ADD SW-COPIES TO WS-BOOK-TOTAL
                   RETURN SORT-WORK-FILE
                       AT END MOVE "Y" TO WS-SORT-EOF
                   END-RETURN
               END-PERFORM

               PERFORM FIND-BOOK-DETAILS
               PERFORM INSERT-IN-TOP-TEN
           END-PERFORM

           PERFORM VARYING WS-RANK FROM 1 BY 1
               UNTIL WS-RANK > WS-ENTRY-COUNT
               PERFORM WRITE-RANKED-BOOK
           END-PERFORM

           MOVE SPACES TO REPORT-RECORD
           WRITE REPORT-RECORD
           WRITE REPORT-RECORD FROM WS-FOOTING

           CLOSE REPORT-FILE
           CLOSE BOOK-MASTER-FILE.

       FIND-BOOK-DETAILS.
           PERFORM UNTIL WS-MASTER-EOF = "Y"
               OR BM-BOOK-NUMBER >= WS-CURRENT-BOOK
               READ BOOK-MASTER-FILE
                   AT END MOVE "Y" TO WS-MASTER-EOF
               END-READ
           END-PERFORM.

       INSERT-IN-TOP-TEN.
           MOVE 1 TO WS-POSITION
           PERFORM UNTIL WS-POSITION > WS-ENTRY-COUNT
               OR WS-BOOK-TOTAL > WS-TOP-SALES(WS-POSITION)
               ADD 1 TO WS-POSITION
           END-PERFORM

           IF WS-POSITION <= 10
               IF WS-ENTRY-COUNT < 10
                   ADD 1 TO WS-ENTRY-COUNT
               END-IF

               MOVE WS-ENTRY-COUNT TO WS-SOURCE-INDEX
               COMPUTE WS-DEST-INDEX = WS-SOURCE-INDEX + 1

               PERFORM UNTIL WS-SOURCE-INDEX < WS-POSITION
                   MOVE WS-TOP-ENTRY(WS-SOURCE-INDEX)
                       TO WS-TOP-ENTRY(WS-DEST-INDEX)
                   SUBTRACT 1 FROM WS-SOURCE-INDEX
                   SUBTRACT 1 FROM WS-DEST-INDEX
               END-PERFORM

               MOVE WS-CURRENT-BOOK TO WS-TOP-BOOK(WS-POSITION)
               MOVE BM-BOOK-TITLE TO WS-TOP-TITLE(WS-POSITION)
               MOVE BM-AUTHOR-NAME TO WS-TOP-AUTHOR(WS-POSITION)
               MOVE WS-BOOK-TOTAL TO WS-TOP-SALES(WS-POSITION)
           END-IF.

       WRITE-RANKED-BOOK.
           MOVE SPACES TO REPORT-RECORD
           MOVE WS-TOP-SALES(WS-RANK) TO WS-PRINT-SALES
           STRING
               WS-RANK DELIMITED BY SIZE
               ".    " DELIMITED BY SIZE
               WS-TOP-BOOK(WS-RANK) DELIMITED BY SIZE
               "   " DELIMITED BY SIZE
               WS-TOP-TITLE(WS-RANK) DELIMITED BY SIZE
               "   " DELIMITED BY SIZE
               WS-TOP-AUTHOR(WS-RANK) DELIMITED BY SIZE
               "   " DELIMITED BY SIZE
               FUNCTION TRIM(WS-PRINT-SALES) DELIMITED BY SIZE
               INTO REPORT-RECORD
           END-STRING
           WRITE REPORT-RECORD.
