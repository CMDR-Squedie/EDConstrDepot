object SysActions: TSysActions
  Left = 0
  Top = 0
  Width = 640
  Height = 480
  TabOrder = 0
  object PopupMenu2: TPopupMenu
    OnPopup = PopupMenu2Popup
    Left = 252
    Top = 52
    object AddConstructionMenuItem: TMenuItem
      Caption = 'Add Construction'
      OnClick = AddConstructionMenuItemClick
    end
    object QuickAddOrbitalSubMenu: TMenuItem
      Caption = 'Quick Add Orbital'
    end
    object QuickAddSurfaceSubMenu: TMenuItem
      Caption = 'Quick Add Surface'
    end
    object QuickAddAsSubMenu: TMenuItem
      Caption = 'Quick Add as'
      object QuickAddAsPlannedMenuItem: TMenuItem
        AutoCheck = True
        Caption = 'Planned'
        Checked = True
        RadioItem = True
      end
      object QuickAddAsInProgressMenuItem: TMenuItem
        AutoCheck = True
        Caption = 'In Progress'
        RadioItem = True
      end
      object QuickAddAsFinishedMenuItem: TMenuItem
        AutoCheck = True
        Caption = 'Finished'
        RadioItem = True
      end
    end
    object SetTypeSubMenu: TMenuItem
      Caption = 'Set Type'
    end
    object DeleteConstructionMenuItem: TMenuItem
      Caption = 'Delete Construction'
      OnClick = DeleteConstructionMenuItemClick
    end
    object N9: TMenuItem
      Caption = '-'
    end
    object ConstructionTypesMenuItem: TMenuItem
      Caption = 'Construction Types'
      OnClick = ConstructionTypesMenuItemClick
    end
    object SolverMenuItem: TMenuItem
      Caption = 'Colony Planner...'
      OnClick = SolverMenuItemClick
    end
    object N4: TMenuItem
      Caption = '-'
    end
    object AddSignalsSubMenu: TMenuItem
      Caption = 'Signals'
      object AddBioSignalsMenuItem: TMenuItem
        Caption = 'Add Biological'
        OnClick = AddBioSignalsMenuItemClick
      end
      object AddGeoSignalsMenuItem: TMenuItem
        Tag = 1
        Caption = 'Add Geological'
        OnClick = AddBioSignalsMenuItemClick
      end
      object N5: TMenuItem
        Caption = '-'
      end
      object Reset1: TMenuItem
        Tag = -1
        Caption = 'Clear'
        OnClick = AddBioSignalsMenuItemClick
      end
    end
    object ResourceReserveSubMenu: TMenuItem
      Caption = 'Resource Reserve'
      object PristineReserveMenuItem: TMenuItem
        Caption = 'Pristine'
      end
      object Major1: TMenuItem
        Tag = 1
        Caption = 'Major'
      end
      object Normal1: TMenuItem
        Tag = 4
        Caption = 'Common'
      end
      object Low1: TMenuItem
        Tag = 2
        Caption = 'Low'
      end
      object Depleted1: TMenuItem
        Tag = 3
        Caption = 'Depleted'
      end
      object N6: TMenuItem
        Caption = '-'
      end
      object Reset2: TMenuItem
        Tag = -1
        Caption = 'Clear (default)'
      end
    end
    object BodyCommentMenuItem: TMenuItem
      Caption = 'Body Info...'
      OnClick = BodyCommentMenuItemClick
    end
    object SetPrimaryLocationMenuItem: TMenuItem
      Caption = 'Set Primary Location'
      OnClick = SetPrimaryLocationMenuItemClick
    end
    object N3: TMenuItem
      Caption = '-'
    end
    object SetAsActiveMenuItem: TMenuItem
      Caption = 'Set As Active'
      OnClick = SetAsActiveMenuItemClick
    end
    object GroupAddRemoveMenuItem: TMenuItem
      Caption = 'Group Add/Remove'
      OnClick = GroupAddRemoveMenuItemClick
    end
    object MarketInfoMenuItem: TMenuItem
      Caption = 'Market Info'
      OnClick = MarketInfoMenuItemClick
    end
    object MarketHistoryMenuItem: TMenuItem
      Caption = 'Market History'
      OnClick = MarketHistoryMenuItemClick
    end
    object N7: TMenuItem
      Caption = '-'
    end
    object CopyAllMenuItem: TMenuItem
      Caption = 'Copy All'
      Enabled = False
    end
  end
end
