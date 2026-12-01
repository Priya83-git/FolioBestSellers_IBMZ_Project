FOLIO SOCIETY BEST SELLERS - IBM Z Xplore package
=================================================

CONTENTS
--------
source/BESTSELLERS.cbl       COBOL source (free source format)
data/BOOKMF.dat              Book master input; 55 bytes per record
data/BOOKSALES.dat           Sales input; 8 bytes per record
jcl/COMPILE_AND_RUN.jcl      IBM Enterprise COBOL compile/link/run JCL template

IMPORTANT
---------
1. This package is a starter project for an IBM z/OS environment using
   Enterprise COBOL and the IGYWCLG cataloged procedure.
2. The JCL is a TEMPLATE. Replace every YOURHLQ with your actual dataset
   high-level qualifier. Your installation may use a different compiler
   procedure name or compiler setup.
3. Allocate/upload the source member and input data sets with fixed records:
      Source: YOURHLQ.COBOL(BESTSELLERS)
      Master: YOURHLQ.DATA.BOOKMF   RECFM=FB, LRECL=55
      Sales:  YOURHLQ.DATA.BOOKSALE RECFM=FB, LRECL=8
      Load:   YOURHLQ.LOAD          PDS/PDSE load library
4. Allocate the master and sales data sets before uploading the supplied
   data files. Upload as text/ASCII-to-EBCDIC with record format preserved.
   Do not upload the .dat files as one long record.
5. The report output data set is created by the JCL as FB, LRECL=132.
6. Some IBM Z Xplore accounts restrict dataset allocation, compiler
   procedures, or output dataset names. If a JCL step fails, share the
   complete JESJCL, JESMSGLG and JESYSMSG output before changing anything.

PROGRAM LOGIC
-------------
- SORT the sales records by book number.
- RELEASE only normal-sale (N) records to the sort.
- RETURN sorted records and total copies by book number.
- Read the ascending Book Master File to obtain title and author.
- Maintain the ten highest totals in a table.
- Write the ranked report to the REPORT DD.

DATA FORMAT
-----------
BOOKMF:   Book number (5) + title (25) + author (25) = 55 bytes.
BOOKSALE: Book number (5) + copies (2) + status (1) = 8 bytes.
Statuses: N = normal sale, F = free gift, R = reduced price.

NEXT STEPS
----------
1. Confirm your IBM Z Xplore connection in Zowe Explorer.
2. Find your actual user ID / high-level qualifier.
3. Create the datasets with the attributes above.
4. Upload the source member and the two input files.
5. Adjust the JCL template to your site's compiler procedure and HLQ.
6. Submit the JCL and inspect the job spool and BSLIST output.

Do not assume this JCL will submit unchanged: IBM Z Xplore training
systems can have account-specific dataset naming and compiler procedures.
