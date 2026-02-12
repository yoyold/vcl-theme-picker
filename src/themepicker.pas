{
                  ########################################################
                  ###                                                  ###
                  ###                Author: Lukas Dony                ###
                  ###                                                  ###
                  ###              Improved: 2026-02-12                ###
                  ###                                                  ###
                  ###                   License: MIT                   ###
                  ###                                                  ###
                  ###    For more information visit the github repo    ###
                  ###                                                  ###
                  ###    https://github.com/yoyold/vcl-theme-picker    ###
                  ###                                                  ###
                  ########################################################

  Improvements over original:
  - Fixed missing begin..end block bug in ChangeThemeLocation
  - Fixed duplicate CreateForm in .dpr
  - Replaced TCheckListBox with TListBox (single-select by design)
  - Added runtime .vsf loading via TStyleManager.LoadFromFile
  - Added live preview panel with common VCL controls
  - Added search/filter for theme names
  - Added "Revert" button to restore original theme
  - Pre-populates with already-registered styles on startup
  - Highlights currently active theme
  - Shows theme count
  - Error handling for corrupt .vsf files
  - Exposed SelectedThemeName as public property
  - No longer clobbers FThemeName during list population
}

unit themepicker;

interface

uses
  Winapi.Windows, Winapi.Messages,
  System.SysUtils, System.Variants, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs,
  Vcl.StdCtrls, Vcl.Buttons, Vcl.ExtCtrls, Vcl.ComCtrls;

type
  TVCLThemepickerDlg = class(TForm)
    MainPanel: TPanel;
    TopPanel: TPanel;
    LeftPanel: TPanel;
    RightPanel: TPanel;
    BottomPanel: TPanel;
    SplitterVertical: TSplitter;

    ThemeLocationLbl: TLabel;
    ThemeCountLbl: TLabel;
    ActiveThemeLbl: TLabel;
    PreviewLabel: TLabel;

    SetThemeLocationBtn: TBitBtn;
    ConfirmBtn: TBitBtn;
    ExitBtn: TBitBtn;
    RevertBtn: TBitBtn;

    SearchEdit: TEdit;
    ThemeListBox: TListBox;

    PreviewGroupBox: TGroupBox;
    PreviewEdit: TEdit;
    PreviewMemo: TMemo;
    PreviewCheckBox: TCheckBox;
    PreviewRadioButton: TRadioButton;
    PreviewComboBox: TComboBox;
    PreviewProgressBar: TProgressBar;
    PreviewButton: TButton;
    PreviewBitBtn: TBitBtn;

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure SetThemeLocationBtnClick(Sender: TObject);
    procedure ThemeListBoxClick(Sender: TObject);
    procedure ThemeListBoxDblClick(Sender: TObject);
    procedure SearchEditChange(Sender: TObject);
    procedure RevertBtnClick(Sender: TObject);

  private
    FThemeLocation: string;
    FThemeName: string;
    FOriginalThemeName: string;
    FAllThemeNames: TStringList;  // master list (unfiltered)

    procedure PopulateRegisteredStyles;
    procedure LoadThemesFromFolder;
    procedure ApplyFilter;
    procedure UpdateThemeCount;
    procedure SelectCurrentTheme;
    procedure ApplyTheme(const AThemeName: string);
    procedure UpdateActiveThemeLabel;

  public
    /// <summary>
    ///   Returns the name of the theme selected by the user after ShowModal = mrOk.
    /// </summary>
    property SelectedThemeName: string read FThemeName;
  end;

var
  VCLThemepickerDlg: TVCLThemepickerDlg;  // delete this when using as a modal dialog


implementation

{$R *.dfm}

uses
  Vcl.FileCtrl, Vcl.Themes, System.IOUtils;


{ ---- Form lifecycle ---- }

procedure TVCLThemepickerDlg.FormCreate(Sender: TObject);
begin
  FAllThemeNames := TStringList.Create;
  FAllThemeNames.Sorted := True;
  FAllThemeNames.Duplicates := dupIgnore;

  // Remember the style that was active when the dialog opened
  FOriginalThemeName := TStyleManager.ActiveStyle.Name;
  FThemeName := FOriginalThemeName;

  PopulateRegisteredStyles;
  ApplyFilter;
  SelectCurrentTheme;
  UpdateActiveThemeLabel;
end;

procedure TVCLThemepickerDlg.FormDestroy(Sender: TObject);
begin
  FAllThemeNames.Free;
end;


{ ---- Populate theme names ---- }

procedure TVCLThemepickerDlg.PopulateRegisteredStyles;
var
  LName: string;
begin
  FAllThemeNames.BeginUpdate;
  try
    for LName in TStyleManager.StyleNames do
    begin
      try
        // Accessing a style name can trigger a lazy load that throws
        // if the .vsf path from the .dproj is invalid
        if TStyleManager.IsValidStyle(LName) then
          FAllThemeNames.Add(LName)
        else
          FAllThemeNames.Add(LName); // still list it, user can re-load from folder
      except
        // Style is registered but broken — list it anyway
        FAllThemeNames.Add(LName);
      end;
    end;
  finally
    FAllThemeNames.EndUpdate;
  end;
end;

procedure TVCLThemepickerDlg.LoadThemesFromFolder;
var
  LSearchRec: TSearchRec;
  LName: string;
  LFilePath: string;
  LFolder: string;
begin
  LFolder := IncludeTrailingPathDelimiter(FThemeLocation);

  FAllThemeNames.BeginUpdate;
  try
    if FindFirst(LFolder + '*.vsf', faAnyFile, LSearchRec) = 0 then
    begin
      repeat
        LName := TPath.GetFileNameWithoutExtension(LSearchRec.Name);
        LFilePath := LFolder + LSearchRec.Name;

        // Try to register the style if not already known.
        // Note: IsValidStyle / TrySetStyle can throw EFOpenError if a style
        // was pre-registered in the .dproj with a path that no longer exists.
        // We catch everything and fall back to loading from the selected folder.
        try
          if not TStyleManager.IsValidStyle(LName) then
            TStyleManager.LoadFromFile(LFilePath);
        except
          on E: Exception do
          begin
            // Style might be registered but with a broken path — try re-loading
            try
              TStyleManager.LoadFromFile(LFilePath);
            except
              // Truly broken file, skip it
              Continue;
            end;
          end;
        end;

        FAllThemeNames.Add(LName);
      until FindNext(LSearchRec) <> 0;
      FindClose(LSearchRec);
    end;
  finally
    FAllThemeNames.EndUpdate;
  end;
end;


{ ---- Filter / display ---- }

procedure TVCLThemepickerDlg.ApplyFilter;
var
  I: Integer;
  LFilter: string;
begin
  LFilter := LowerCase(Trim(SearchEdit.Text));

  ThemeListBox.Items.BeginUpdate;
  try
    ThemeListBox.Items.Clear;
    for I := 0 to FAllThemeNames.Count - 1 do
    begin
      if (LFilter = '') or (Pos(LFilter, LowerCase(FAllThemeNames[I])) > 0) then
        ThemeListBox.Items.Add(FAllThemeNames[I]);
    end;
  finally
    ThemeListBox.Items.EndUpdate;
  end;

  UpdateThemeCount;
  SelectCurrentTheme;
end;

procedure TVCLThemepickerDlg.UpdateThemeCount;
begin
  ThemeCountLbl.Caption := Format('%d of %d themes shown',
    [ThemeListBox.Items.Count, FAllThemeNames.Count]);
end;

procedure TVCLThemepickerDlg.SelectCurrentTheme;
var
  LIdx: Integer;
begin
  LIdx := ThemeListBox.Items.IndexOf(TStyleManager.ActiveStyle.Name);
  if LIdx >= 0 then
    ThemeListBox.ItemIndex := LIdx;
end;

procedure TVCLThemepickerDlg.UpdateActiveThemeLabel;
begin
  ActiveThemeLbl.Caption := 'Current: ' + TStyleManager.ActiveStyle.Name;
end;


{ ---- Theme switching ---- }

procedure TVCLThemepickerDlg.ApplyTheme(const AThemeName: string);
begin
  if AThemeName = '' then
    Exit;

  try
    TStyleManager.TrySetStyle(AThemeName);
    FThemeName := AThemeName;
    UpdateActiveThemeLabel;
  except
    on E: Exception do
      MessageDlg('Could not apply theme "' + AThemeName + '":'
        + sLineBreak + E.Message, mtError, [mbOK], 0);
  end;
end;


{ ---- Event handlers ---- }

procedure TVCLThemepickerDlg.SetThemeLocationBtnClick(Sender: TObject);
var
  LocationDialog: TFileOpenDialog;
begin
  LocationDialog := TFileOpenDialog.Create(nil);
  try
    LocationDialog.Title := 'Select themes folder';
    LocationDialog.Options := [fdoPickFolders, fdoPathMustExist];

    if LocationDialog.Execute then
    begin
      FThemeLocation := LocationDialog.FileName;
      ThemeLocationLbl.Caption := FThemeLocation;
      LoadThemesFromFolder;
      ApplyFilter;
    end;
  finally
    LocationDialog.Free;
  end;
end;

procedure TVCLThemepickerDlg.ThemeListBoxClick(Sender: TObject);
begin
  if ThemeListBox.ItemIndex >= 0 then
    ApplyTheme(ThemeListBox.Items[ThemeListBox.ItemIndex]);
end;

procedure TVCLThemepickerDlg.ThemeListBoxDblClick(Sender: TObject);
begin
  // Double-click confirms and closes
  if ThemeListBox.ItemIndex >= 0 then
  begin
    ApplyTheme(ThemeListBox.Items[ThemeListBox.ItemIndex]);
    ModalResult := mrOk;
  end;
end;

procedure TVCLThemepickerDlg.SearchEditChange(Sender: TObject);
begin
  ApplyFilter;
end;

procedure TVCLThemepickerDlg.RevertBtnClick(Sender: TObject);
begin
  ApplyTheme(FOriginalThemeName);
  SelectCurrentTheme;
end;


end.
