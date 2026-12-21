<?php
// Old links and bookmarks point at /download.php, which used to be the
// download page itself. Hugo now builds that page at /download/; serve it
// here unchanged so the old URL keeps working on the web server.
readfile(__DIR__ . '/download/index.html');
