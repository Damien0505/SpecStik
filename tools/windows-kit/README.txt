SpecStik Windows install kit
============================

This kit puts SpecStik on your tinySA from a Windows computer. It saves a copy
of what is on your tinySA first, so you can always go back.

It works with:
  - tinySA, the original one with the 2.8 inch screen
  - tinySA Ultra and Ultra+, with the 4 inch screen

It takes about 15 minutes the first time.


What you need
-------------

  - Your tinySA, charged.
  - A USB cable that carries data. Some cables only charge.
  - SpecStik-Windows-Kit.zip, from the SpecStik releases page.


Step 1. Unpack the kit
----------------------

Right-click SpecStik-Windows-Kit.zip and choose Extract All. The kit does not
work from inside the zip.

The folder it makes already has everything the kit needs to talk to the
tinySA: dfu-util.exe and libusb-1.0.dll. Keep them next to install.bat.


Step 2. Get SpecStik
--------------------

  1. Go to https://github.com/HamRadioDude/SpecStik/releases
  2. Download the file for your tinySA:
       original tinySA:          SpecStik-Basic-(version).bin
       tinySA Ultra or Ultra+:   SpecStik-Ultra-(version).bin
  3. Put it in this kit folder, next to install.bat.


Step 3. Run install.bat
-----------------------

Double-click install.bat. It asks you a few things and tells you what to do at
each step:

  - which tinySA you have,
  - how to put the tinySA in update mode,
  - then it saves a copy of your tinySA in the backups folder,
  - and only then puts SpecStik on it.

If anything goes wrong, it stops and tells you what to do. It never puts
SpecStik on the tinySA if the copy could not be saved.

When it is done: unplug the USB cable and switch the tinySA off and on again.
Your settings and calibration are kept. Then go to Settings, Calibrate, and
run Self Test.


If the tinySA is not found
--------------------------

Windows sometimes needs a different driver for update mode. This only needs
doing once:

  1. Download Zadig from https://zadig.akeo.ie/ and run it.
  2. Click Options, then List All Devices.
  3. Pick STM32 BOOTLOADER from the list.
  4. Make sure the box to the right of the green arrow says WinUSB.
  5. Click Install Driver, or Replace Driver, and wait for it to finish.
  6. Run install.bat again.


Going back
----------

Double-click restore.bat. It lists the copies in the backups folder. Pick one,
and it puts your tinySA back exactly as it was when that copy was saved,
settings and calibration included.

Keep the backups folder. Each copy is named with the date and time it was made.


Can this break my tinySA?
-------------------------

No. Update mode is built into the tinySA's chip and cannot be erased. If
something goes wrong, switch the tinySA off, hold the jog switch in while you
switch it on, and run install.bat or restore.bat again.


If dfu-util is missing
----------------------

If you got install.bat some other way, without dfu-util.exe next to it:

  1. Download dfu-util-0.11-binaries.tar.xz from
     https://dfu-util.sourceforge.net/releases/
  2. Unpack it. Windows 11 can usually do this: right-click the file and choose
     Extract All. If that is not offered, install the free program 7-Zip from
     https://www.7-zip.org/ and use it to extract. 7-Zip may give you a .tar
     file first: extract that one the same way.
  3. Open the dfu-util-0.11-binaries folder, then the win64 folder inside it.
  4. Copy dfu-util.exe and libusb-1.0.dll into this kit folder, next to
     install.bat.


About the included programs
---------------------------

dfu-util.exe and libusb-1.0.dll are free programs made by other people. They
are included unchanged, as built by the dfu-util project for version 0.11.

  - dfu-util 0.11: GNU General Public License version 2. See
    licenses\dfu-util-COPYING.txt.
  - libusb (the version built into dfu-util 0.11 for Windows, commit 1a906274,
    after release 1.0.24): GNU Lesser General Public License version 2.1. See
    licenses\libusb-COPYING.txt.

The source code of both is on the same SpecStik release page as this kit:
dfu-util-0.11.tar.gz and libusb-1.0.24-66-g1a906274-source.tar.gz. It is also
on the projects' own sites: https://dfu-util.sourceforge.net/ and
https://github.com/libusb/libusb


Need help?
----------

Ask at https://github.com/HamRadioDude/SpecStik/issues and say which tinySA
you have and what the window showed. You can copy the text from the window:
right-click the title bar, then Edit, then Select All, then press Enter.
