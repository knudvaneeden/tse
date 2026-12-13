/*
  Extension       Image
  Author          Carlo Hogeveen
  Website         eCarlo.nl/tse
  Compatibility   Windows GUI TSE v4.41.44 (18 Jan 2021) upwards
  Requirement     IrfanView
  Version         v1.0.4   13 Dec 2026


  This extension shows an image in TSE when its file is opened.

  An example image, XmasGift.png, is included to serve as a common frame of
  reference.

  For now the installation of IrfanView in Windows is required.
  IrfanView is an excellent and free Windows image display and conversion tool:
    https://irfanview.com

  Under the hood Image uses IrfanView:
  - To convert other image formats to one it can handle.
  - To scale images to optimally fit in TSE's window.


  INSTALLATION

    Copy this file to TSE's "mac" directorory and compile it there, for example
    by opening the file there in TSE, and applying the Macro -> Compile menu.

    Add the macro's name "Image" to TSE's Macro AutoLoad List and restart TSE.


  TODO
    MUST
    SHOULD
    - Enable other image converters, especially one for Linux.
    - Make TSE's Console and Linux variants show a rough-grained image.
      For example an image of 80 by 25 "pixels", possibly in limited colors.
    - Process images in PPM (.ppm) format without an external program.
      This will be slower, but has the benefit of one less dependency
      and better portability.
    COULD
    - Allow zooming and sliding the image.
      This might especially be handy in non-graphics environments like Linux
      servers. Because of the low resolution it would be very fast there.
    - Allow parameters to display a picture in a specific window part.
    - Show an image as TSE's background. This will have limitations and quirks
      that are better handled in a separate extension.
    WONT


  HISTORY

  v1.0.4       13 Dec 2026
    Store temporary PPM conversions beside the loaded image macro.

  v1.0.3       13 Dec 2026
    Maximize before scaling/drawing; wait for fresh key input.
    Restore original font, dimensions and maximized state.
    QuitFile disabled for crash isolation.

  v1.0.2       1 Feb 2026
    Gives a better message when executing the macro.
    Removed .pdf as an image extension.1

  v1.0.1       6 Jul 2025
    Fixed a bug for spaces in filenames.
    (Found out again that Dos() needs more than just quoted filenames.)

  v1           5 Jul 2025 (3)
    Fized that after viewing an image parts of TSE and the next viewed image
    were hidden by the Windows taskbar.

  v0.0.0.4     5 Jul 2025 (2)
    Fixed that after showing an image TSE's Help colors were corrupted.

  v0.0.0.3     5 Jul 2025
    Fixed that PPM (.ppm) images could not be opened and shown.

  v0.0.0.2     4 Jul 2025 (2)
    Fixed that the XmasGift.png image was shown wrongly scaled,
    not showing the bottom half of the image.

  v0.0.0.1     4 Jul 2025
    Initial "in development" release.
    Contains 4 known bugs.

*/





/*
  T E C H N I C A L   B A C K G R O U N D   I N F O


  IMAGE FORMAT CONVERSION

    There exist many image formats.

    PPM (.ppm) is a super simple, well supported format, that supports
    24-bit RGB colors like modern Windows GUI TSE and Linux TSE variants do,
    and that is easy to process and display in TSE.

    "PPM" stands for "portable pixel map".
    This format has a nice intro in Wikipedia's Netpbm topic:
      https://en.wikipedia.org/wiki/Netpbm

    Its oficial website is:
      https://netpbm.sourceforge.net

    The oficial website explains how to get image format converters,
    with Linux as its main target, but Windows converters being available too.

    By using an external program to automatically convert other image formats
    to PPM format, we can pretend that TSE can display "any" image format.

    A good free Windows image display and conversion tool is IrfanView, which
    works both interactively and from the command-line:
      https://www.irfanview.com

    On a 64-bit Windows system you can find IrfanView's command line options
    documented in the file
      "C:\Program Files\IrfanView\i_options.txt"

    This "Image" macro displays pixels as minuscule characters.
    However, characters are higher than they are wide.
    If we would not take this into account, then a image would be shown
    distorted, namely as higher or less wide than they should be.
    The distortion might vary with the font, but for now Image undistorts
    assuming the Courier New font.

    The PPM format supports some variables that Image does not support yet.
    Currently Image only supports:
    - The binary "P6" format.
      Not the ASCII "P3" one.
    - 8 bits per RGB color component, i.e. 24-bit RGB colors.
      This is the maximum color depth that GUI TSE supports.
      PPM itself unambiguously supports 1 to 8 bits per RGB color component,
      and supports variants of 16-bits and 32-bits per RGB color component.
*/






// Start of compatibility restrictions and mitigations

/*
  If compiled for Linux or with a TSE version below TSE v4.2, then the compiler
  reports a syntax error and hilights the first applicable line below.
*/

#ifdef LINUX
  #define WIN32 FALSE
#endif

#ifndef INTERNAL_VERSION
  Your editor is too old. You need at least TSE v4.41.44 (18 Jan 2021).
#endif

// End of compatibility restrictions and mitigations.





//  Global constants and semi-constants
string  IRFANVIEW_EXE      [MAXSTRINGLEN] = ''
integer MACRO_ID                          = 0
string  MACRO_NAME         [MAXSTRINGLEN] = ''
#define SC_MAXIMIZE                         0xF030
#define SC_RESTORE                          0xF120
string  TMPDATA_BUFFERNAME [MAXSTRINGLEN] = ''
string  TMP_DIR            [MAXSTRINGLEN] = ''
string  VARNAME_IS_IMAGE   [MAXSTRINGLEN] = ''
#define WM_SYSCOMMAND                       0x0112


Datadef KNOWN_IMAGE_EXTENSIONS
  '.3fr'
  '.ai'
  '.arw'
  '.avif'
  '.bmp'
  '.cr'
  '.cr2'
  '.crw'
  '.dds'
  '.dib'
  '.eps'
  '.gif'
  '.heic'
  '.heif'
  '.ico'
  '.ind'
  '.indd'
  '.indt'
  '.jfi'
  '.jfif'
  '.jif'
  '.jp'
  '.jp2'
  '.jpe'
  '.jpeg'
  '.jpf'
  '.jpg'
  '.jpg'
  '.jpk'
  '.jpm'
  '.jpx'
  '.k25'
  '.mj2'
  '.nef'
  '.nrw'
  '.pbm'
  '.pdf'
  '.pef'
  '.pgm'
  '.png'
  '.ppm'
  '.psd'
  '.raw'
  '.rw2'
  '.svg'
  '.svgz'
  '.tif'
  '.tiff'
  '.webp'
  '.xbm'
end KNOWN_IMAGE_EXTENSIONS


dll "<user32.dll>"
  integer proc IsMaximized(integer hwnd): "IsZoomed"
  integer proc SendMessage(integer hwnd, integer msg, integer wparam, integer lparam): "SendMessageA"
end


integer proc num_char_in_string(string c, string s)
  integer result = 0

  if     c == ''
    result = MAXINT
  elseif s <> ''
    result = NumTokens(s, c) - 1
  endif

  return(result)
end num_char_in_string

/*
  The complete rules for passing quoted strings through Dos() are horrible.
  Here we can keep it "simple" because:
  - We know we are calling an external command, i.e. not a command that is
    built into the cmd shell.
  - We quoted all the command parts ourselves.
  - We assume an image filename without characters that have a special meaning
    in the cmd shell. Spaces in names are allowed.
  - We assume a modern cmd shell, not COMMAND.COM.
*/
string proc quote_dos(string cmd)
  string result [MAXSTRINGLEN] = cmd

  if  cmd[1] == '"'
  and num_char_in_string('"', cmd) > 2
    result = '"' + cmd + '"'
  endif

  return(result)
end quote_dos


proc pop_msg_open(string window_title, string msg)
  integer left_margin  = 1
  integer popup_width  = Max(Length(window_title), Length(msg)) + 2
  integer right_margin = 0

  if Length(msg) + 2 < Query(ScreenCols)
    left_margin = Max((Query(ScreenCols) - popup_width) / 2, 1)
  endif

  right_margin = left_margin + popup_width - 1

  PopWinOpen(left_margin,
             Query(ScreenRows) / 2 - 1,
             right_margin,
             Query(ScreenRows) / 2 + 1,
             1, window_title, Query(MenuBorderAttr))
  ClrScr()
  PutStrAttrXY(1, 1, msg, '', Query(MenuTextAttr))
end pop_msg_open


proc pop_msg_close()
  PopWinClose()
end pop_msg_close


string proc get_ppm_syntax_line()
  integer c                = 0
  string  s [MAXSTRINGLEN] = ''

  repeat
    s = ''

    repeat
      c = CurrChar()

      case c
        when _AT_EOL_
          NoOp()
        when 10
          NextChar()
        when 13
          NextChar()
          if CurrChar() == 10
            NextChar()
          endif
        otherwise
          s = s + Chr(c)
      endcase
    until (c in 10, 13)
       or not NextChar()
  until s[1] <> '#'

  return(s)
end get_ppm_syntax_line


integer proc get_ppm_properties(    integer phase,
                                    string  tmp_file,
                                var integer ppm_width,
                                var integer ppm_height,
                                var integer ppm_depth)
  integer ok                         = FALSE
  integer old_on_file_load_hookstate = 0
  integer org_id                     = GetBufferId()
  string  ppm_header  [MAXSTRINGLEN] = ''

  if FileExists(tmp_file)
    GotoBufferId(MACRO_ID)
    old_on_file_load_hookstate = SetHookState(OFF, _ON_FILE_LOAD_)
    LoadBuffer(tmp_file, MAXLINELEN)
    SetHookState(old_on_file_load_hookstate, _ON_FILE_LOAD_)
    EraseDiskFile(tmp_file)
    BegFile()
    ppm_header = get_ppm_syntax_line()

    if ppm_header <> 'P6'
      MsgBox(MACRO_NAME,
             Format('Phase'; phase, ': Illegal PPM Format: "', ppm_header,
                    '".'))
    else
      ppm_header = get_ppm_syntax_line()
      ppm_width  = Val(GetToken(ppm_header, ' ', 1))
      ppm_height = Val(GetToken(ppm_header, ' ', 2))

      if not ppm_width
      or not ppm_height
        MsgBox(MACRO_NAME,
               Format('Phase'; phase, ': Illegal image width and height: "',
                      ppm_header, '".'))
      else
        ppm_header = get_ppm_syntax_line()
        ppm_depth  = Val(ppm_header)

        if ppm_depth <> 255
          MsgBox(MACRO_NAME,
                 Format('Phase'; phase, ': Illegal image Color depth: "',
                        ppm_header, '".'))
        else
          OK = TRUE
        endif
      endif
    endif

    GotoBufferId(org_id)
  else
    MsgBox(MACRO_NAME,
           Format('Phase'; phase, ': Temporary file not found:', Chr(13),
                  QuotePath(tmp_file)))
  endif

  return(ok)
end get_ppm_properties


integer proc get_next_char()
  integer c = CurrChar()

  if c == _AT_EOL_
    NextChar()
    c = CurrChar()

    if c == _AT_EOL_
      c = 0
    endif
  endif

  NextChar()
  return(c)
end get_next_char


proc draw_image(integer ppm_width, integer ppm_height, integer ppm_depth)
  integer b                            = 0
  integer column                       = 0
  integer dummy                        = 0
  integer g                            = 0
  integer gfx_screen_cols              = 0
  integer gfx_screen_rows              = 0
  integer index_fg_bg_colors           = Color(Intense Bright Black ON White)
  integer old_color_table_value        = GetColorTableValue(_BACKGROUND_, _WHITE_)
  integer org_id                       = GetBufferId()
  integer r                            = 0
  integer row                          = 0

  // Avoid compiler warning
  if FALSE
    dummy = ppm_depth
    dummy = dummy
  endif

  GotoBufferId(MACRO_ID)
  // The cursor is on the first color component of the first pixel.

  gfx_screen_cols = Query(ScreenCols)
  gfx_screen_rows = Query(ScreenRows)
  if ppm_width < 1 or ppm_height < 1
  or ppm_width > gfx_screen_cols or ppm_height > gfx_screen_rows
    GotoBufferId(org_id)
    return()
  endif
  PopWinOpen(1, 1, gfx_screen_cols, gfx_screen_rows, 0, '', Color(Intense Bright Yellow ON Blue))

  for row = 1 to ppm_height
    for column = 1 to ppm_width
      r = get_next_char()
      g = get_next_char()
      b = get_next_char()
      SetColorTableValue(_BACKGROUND_, _WHITE_, r * 65536 + g * 256 + b)
      PutStrAttrXY(column, row, ' ', '', index_fg_bg_colors)
    endfor
    KeyPressed()
  endfor

  SetColorTableValue(_BACKGROUND_, _WHITE_, old_color_table_value)

  // Discard keys queued before the prompt (e.g. PushKey(<Enter>)).
  while KeyPressed()
    GetKey()
  endwhile

  pop_msg_open(MACRO_NAME, '<Press any key>')
  while not KeyPressed()
    Delay(9)
  endwhile
  GetKey()
  pop_msg_close()
  PopWinClose()

  GotoBufferId(org_id)
end draw_image


integer proc get_scaled_properties(    integer ppm_width,
                                       integer ppm_height,
                                       integer gfx_screen_cols,
                                       integer gfx_screen_rows,
                                   var integer scaled_width,
                                   var integer scaled_height)
  integer ok = TRUE

  //  I held a physical ruler over a test-square on my monitor.   :-)
  //  For Courier New size 2, characters are 1.5 times more high than wide.
  scaled_width  = ppm_width * 150 / 100
  scaled_height = ppm_height

  //  Now scale both dimensions equally to best fit the image in the screen.
  //  xx To check: The conditions might e.g. need to be based on permillages.
  if scaled_width < gfx_screen_cols
    if scaled_height < gfx_screen_rows
      //  The image's width and height are both smaller than the screen.
      if 1000 * gfx_screen_cols / scaled_width < 1000 * gfx_screen_rows / scaled_height
        //  The image's width closest fits the screen.
        //  Enlarge the width exactly and enlarge the height proportionally.
        scaled_height = 1000 * gfx_screen_cols / scaled_width * scaled_height / 1000
        scaled_width  = gfx_screen_cols
      else
        //  The image's height closest fits the screen.
        //  Enlarge the heigth to fit exactly and enlarge the width proportionally.
        scaled_width  = 1000 * gfx_screen_rows / scaled_height * scaled_width / 1000
        scaled_height = gfx_screen_rows
      endif
    else
      //  Only the image's height will not fit in the screen.
      //  Reduce the heigth to fit exactly and reduce the width proportionally.
      scaled_width  = 1000 * gfx_screen_rows / scaled_height * scaled_width / 1000
      scaled_height = gfx_screen_rows
    endif
  else
    if scaled_height > gfx_screen_rows
      //  The image's width and height are both larger than the screen.
      if 1000 * scaled_width / gfx_screen_cols < 1000 * scaled_height / gfx_screen_rows
        //  The image's height most exceeds the screen.
        //  Reduce the heigth to fit exactly and adjust the width proportionally.
        scaled_width  = 1000 * gfx_screen_rows / scaled_height * scaled_width / 1000
        scaled_height = gfx_screen_rows
      else
        //  The image's width most exceeds the screen.
        //  Reduce the width to fit exactly and adjust the height proportionally.
        scaled_height = 1000 * gfx_screen_cols / scaled_width * scaled_height / 1000
        scaled_width  = gfx_screen_cols
      endif
    else
      //  Only the image's width will not fit in the screen.
      //  Reduce the width to fit exactly and reduce the height proportionally.
      scaled_height = 1000 * gfx_screen_cols / scaled_width * scaled_height / 1000
      scaled_width  = gfx_screen_cols
    endif
  endif

  return(ok)
end get_scaled_properties


proc process_image()
  string  cmd        [MAXSTRINGLEN] = ''
  integer gfx_screen_cols           = 0
  integer gfx_screen_rows           = 0
  integer ppm_depth                 = 0
  integer ppm_height                = 0
  integer ppm_width                 = 0
  integer scaled_height             = 0
  integer scaled_width              = 0
  string  tmp_file   [MAXSTRINGLEN] = ''
  integer was_maximized             = 0
  integer txt_screen_rows           = 0
  integer txt_screen_cols           = 0
  integer txt_font_size             = 0
  integer txt_font_flags            = 0
  string  txt_font_name[MAXSTRINGLEN] = ''
  integer gfx_font_size             = 0
  integer gfx_font_flags            = 0
  string  gfx_font_name[MAXSTRINGLEN] = ''

  GetFont(txt_font_name, txt_font_size, txt_font_flags)
  txt_screen_rows = Query(ScreenRows)
  txt_screen_cols = Query(ScreenCols)
  was_maximized = IsMaximized(GetWinHandle())

  SendMessage(GetWinHandle(), WM_SYSCOMMAND, SC_MAXIMIZE, 0)
  Delay(9)
  KeyPressed()

  FileChanged(FALSE)

  pop_msg_open(MACRO_NAME, ' Converting image (1/2) ... ')
  tmp_file = MakeTempName(TMP_DIR, '.ppm')
  cmd = Format(QuotePath(IRFANVIEW_EXE);
               QuotePath(CurrFilename());
               '/bpp=24 /convert=',
               QuotePath(tmp_file))
  cmd = quote_dos(cmd)
  Dos(cmd, _DONT_PROMPT_|_DONT_CLEAR_|_START_HIDDEN_|_RETURN_CODE_)
  pop_msg_close()

  if get_ppm_properties(1, tmp_file, ppm_width, ppm_height, ppm_depth)
    SetFont('Courier New', 2, 0)
    SendMessage(GetWinHandle(), WM_SYSCOMMAND, SC_MAXIMIZE, 0)
    Delay(9)
    KeyPressed()
    GetFont(gfx_font_name, gfx_font_size, gfx_font_flags)
    gfx_screen_cols = Query(ScreenCols)
    gfx_screen_rows = Query(ScreenRows)
    if gfx_font_name == 'Courier New'
    and gfx_font_size == 2
    and gfx_font_flags == 0
      if get_scaled_properties(ppm_width, ppm_height,
                               gfx_screen_cols, gfx_screen_rows,
                               scaled_width, scaled_height)
        pop_msg_open(MACRO_NAME, ' Converting image (2/2) ... ')
        cmd = Format(QuotePath(IRFANVIEW_EXE);
                     QuotePath(CurrFilename());
                     '/bpp=24 /resample /resize=(', scaled_width, ',', scaled_height,
                     ') /convert=',
                     QuotePath(tmp_file))
        cmd = quote_dos(cmd)
        Dos(cmd, _DONT_PROMPT_|_DONT_CLEAR_|_START_HIDDEN_|_RETURN_CODE_)
        pop_msg_close()

        if get_ppm_properties(2, tmp_file, ppm_width, ppm_height, ppm_depth)
          draw_image(ppm_width, ppm_height, ppm_depth)
        endif
      endif
    endif
  endif

  // Restore after all image popups have been closed.
  SetFont(txt_font_name, txt_font_size, txt_font_flags)
  if was_maximized
    SendMessage(GetWinHandle(), WM_SYSCOMMAND, SC_MAXIMIZE, 0)
  else
    SendMessage(GetWinHandle(), WM_SYSCOMMAND, SC_RESTORE, 0)
    Delay(9)
    KeyPressed()
    SetVideoRowsCols(txt_screen_rows, txt_screen_cols)
  endif
  Delay(9)
  KeyPressed()

  QuitFile() // Disabled during crash investigation.
end process_image


proc on_first_edit()
  if GetBufferInt(VARNAME_IS_IMAGE)
    DelBufferVar(VARNAME_IS_IMAGE)

    //  It seems logical to set browse mode just after loading the file,
    //  but one of my other macros then makes TSE hang.
    //  This is probably the fault of that other macro.
    //  This does not make sense for a binary file.
    //  No high prio: To be researched when convenient.

    // BrowseMode(TRUE)

    process_image()
  endif
end on_first_edit


proc on_file_load()
  if GetBufferInt(CurrExt(), MACRO_ID)
    BinaryMode(MAXLINELEN)
    SetBufferInt(VARNAME_IS_IMAGE, TRUE)
  endif
end on_file_load


proc WhenLoaded()
  string  ext [MAXSTRINGLEN] = ''
  integer org_id             = GetBufferId()

  MACRO_NAME = SplitPath(CurrMacroFilename(), _NAME_)

  if not isGUI()
    PurgeMacro(MACRO_NAME)
    return()
  endif

  TMPDATA_BUFFERNAME = MACRO_NAME + ':TmpData'
  VARNAME_IS_IMAGE   = MACRO_NAME + ':IsImage'

  // IRFANVIEW_EXE = 'C:\Program Files\IrfanView\i_view64.exe' // old [kn, ri, fr, 06-02-2026 00:00:19]
  IRFANVIEW_EXE = 'G:\GRAPHICS\IRFANVIEW\i_view64.exe' // new [kn, ri, fr, 06-02-2026 00:00:28]
  if not FileExists(IRFANVIEW_EXE)
    IRFANVIEW_EXE = 'C:\Program Files (x86)\IrfanView\i_view32.exe'
    if not FileExists(IRFANVIEW_EXE)
      IRFANVIEW_EXE = ''
      MsgBox(MACRO_NAME,
             'Error: IrfanView not found.')
      PurgeMacro(CurrMacroFilename())
    endif
  endif

  MACRO_ID = CreateTempBuffer()
  ChangeCurrFilename(TMPDATA_BUFFERNAME,
                     _DONT_PROMPT_|_DONT_EXPAND_|_OVERWRITE_)
  PushBlock()
  InsertData(KNOWN_IMAGE_EXTENSIONS)
  PopBlock()
  BegFile()

  repeat
    ext = GetText(1, MAXSTRINGLEN)

    if      ext[1] == '.'
    and not GetBufferInt(ext, MACRO_ID)
      SetBufferInt(ext, TRUE, MACRO_ID)
    endif
  until not Down()

  EmptyBuffer()
  GotoBufferId(org_id)

  TMP_DIR = SplitPath(CurrMacroFilename(), _DRIVE_|_PATH_)
  if Length(TMP_DIR) == 0
    MsgBox(MACRO_NAME, 'Cannot determine image macro directory.')
    PurgeMacro(CurrMacroFilename())
    return()
  endif
  if TMP_DIR[Length(TMP_DIR)] <> Chr(92)
  and TMP_DIR[Length(TMP_DIR)] <> '/'
    TMP_DIR = TMP_DIR + Chr(92)
  endif
  if not (FileExists(TMP_DIR) & _DIRECTORY_)
    MsgBox(MACRO_NAME, 'Image macro directory not found.')
    PurgeMacro(CurrMacroFilename())
    return()
  endif

  Hook(_ON_FILE_LOAD_ , on_file_load)
  Hook(_ON_FIRST_EDIT_, on_first_edit)
end WhenLoaded


proc Main()
  if isGUI()
    MsgBox(MACRO_NAME,
           Format('The "', MACRO_NAME, '" macro is loaded.',
                  Chr(13),
                  'You can now try to open a file that has an image extension.'))
  else
    MsgBox(MACRO_NAME,
           'This extension only works in the GUI variant of TSE.' )
  endif
end Main

