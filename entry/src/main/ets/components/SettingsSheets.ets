import {
  AVATAR_OPTIONS,
  AvatarId,
  AvatarOption,
  getAvatarResource,
  ThemeMode
} from '../model/Models';
import { PreparedBackup } from '../storage/BackupStore';
import { ThemeTokens } from '../theme/Theme';

@Component
export struct AvatarPickerSheet {
  @Prop t: ThemeTokens;
  @Prop avatarId: AvatarId;
  @Prop bottomAvoidVp: number;
  onSelect: (opt: AvatarOption) => void = () => {};

  build() {
    Column({ space: 16 }) {
      Text('选择你的小动物头像')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.t.text1)
        .width('100%')

      Grid() {
        ForEach(AVATAR_OPTIONS, (opt: AvatarOption) => {
          GridItem() {
            Column({ space: 8 }) {
              Image(getAvatarResource(opt.id))
                .width(72)
                .height(72)
                .borderRadius(18)
                .border({
                  width: this.avatarId === opt.id ? 2.5 : 1,
                  color: this.avatarId === opt.id ? this.t.brand : this.t.hairline,
                  radius: 18
                })
                .clip(true)
              Text(opt.label)
                .fontSize(13)
                .fontWeight(this.avatarId === opt.id ? FontWeight.Medium : FontWeight.Regular)
                .fontColor(this.avatarId === opt.id ? this.t.brandInk : this.t.text2)
            }
            .padding({ top: 6, bottom: 6 })
            .onClick(() => { this.onSelect(opt); })
          }
        }, (opt: AvatarOption) => `${opt.id}_${this.avatarId === opt.id}`)
      }
      .columnsTemplate('1fr 1fr 1fr')
      .columnsGap(12)
      .rowsGap(16)
      .width('100%')
      .height(230)
    }
    .width('100%')
    .padding({ left: 20, right: 20, top: 8, bottom: this.bottomAvoidVp + 28 })
  }
}

@Component
export struct SettingsSheet {
  @Prop t: ThemeTokens;
  @Prop avatarId: AvatarId;
  @Prop themeMode: ThemeMode;
  @Prop bottomAvoidVp: number;
  @Prop backupBusy: boolean;
  @Prop backupMessage: string;
  @Prop pendingBackup: PreparedBackup | null;
  @Prop dataBusy: boolean;
  @Prop dataReadError: boolean;

  onSelectAvatar: (opt: AvatarOption) => void = () => {};
  onSetThemeMode: (mode: ThemeMode) => void = () => {};
  onExportBackup: () => void = () => {};
  onSelectBackup: () => void = () => {};
  onCancelBackupRestore: () => void = () => {};
  onConfirmBackupRestore: () => void = () => {};
  onClearAll: () => void = () => {};
  onOpenPrivacy: () => void = () => {};

  @State showClearConfirm: boolean = false;

  build() {
    Scroll() {
      Column({ space: 14 }) {
        Text('设置与隐私')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.t.text1)
          .width('100%')

        Column({ space: 8 }) {
          Text('选择头像').fontSize(13).fontColor(this.t.text2)
          Row({ space: 8 }) {
            ForEach(AVATAR_OPTIONS, (opt: AvatarOption) => {
              Column({ space: 4 }) {
                Image(getAvatarResource(opt.id))
                  .width(44).height(44).borderRadius(12)
                  .border({
                    width: this.avatarId === opt.id ? 2 : 1,
                    color: this.avatarId === opt.id ? this.t.brand : this.t.hairline,
                    radius: 12
                  })
                  .clip(true)
                Text(opt.label)
                  .fontSize(10)
                  .fontColor(this.avatarId === opt.id ? this.t.brandInk : this.t.text3)
              }
              .layoutWeight(1)
              .enabled(!this.backupBusy && !this.dataBusy && !this.dataReadError)
              .onClick(() => { this.onSelectAvatar(opt); })
            }, (opt: AvatarOption) => `set_${opt.id}_${this.avatarId === opt.id}`)
          }
          .width('100%')
        }
        .width('100%').alignItems(HorizontalAlign.Start)

        Column({ space: 8 }) {
          Text('外观主题').fontSize(13).fontColor(this.t.text2)
          Row({ space: 6 }) {
            Text('跟随系统')
              .layoutWeight(1).height(32).textAlign(TextAlign.Center).fontSize(13).fontWeight(FontWeight.Medium)
              .fontColor(this.themeMode === 'system' ? this.t.text1 : this.t.text2)
              .backgroundColor(this.themeMode === 'system' ? this.t.surface : Color.Transparent)
              .borderRadius(8)
              .enabled(!this.backupBusy && !this.dataBusy && !this.dataReadError)
              .onClick(() => { this.onSetThemeMode('system'); })
            Text('奶油浅色')
              .layoutWeight(1).height(32).textAlign(TextAlign.Center).fontSize(13).fontWeight(FontWeight.Medium)
              .fontColor(this.themeMode === 'light' ? this.t.text1 : this.t.text2)
              .backgroundColor(this.themeMode === 'light' ? this.t.surface : Color.Transparent)
              .borderRadius(8)
              .enabled(!this.backupBusy && !this.dataBusy && !this.dataReadError)
              .onClick(() => { this.onSetThemeMode('light'); })
            Text('可可深色')
              .layoutWeight(1).height(32).textAlign(TextAlign.Center).fontSize(13).fontWeight(FontWeight.Medium)
              .fontColor(this.themeMode === 'dark' ? this.t.text1 : this.t.text2)
              .backgroundColor(this.themeMode === 'dark' ? this.t.surface : Color.Transparent)
              .borderRadius(8)
              .enabled(!this.backupBusy && !this.dataBusy && !this.dataReadError)
              .onClick(() => { this.onSetThemeMode('dark'); })
          }
          .width('100%').padding(4).backgroundColor(this.t.subtle).borderRadius(12)
        }
        .width('100%').alignItems(HorizontalAlign.Start)

        Row({ space: 10 }) {
          Button('导出备份文件')
            .layoutWeight(1).height(42).borderRadius(10).fontSize(13)
            .fontColor(this.t.text1).backgroundColor(this.t.subtle)
            .enabled(!this.backupBusy && !this.dataBusy && !this.dataReadError)
            .onClick(() => {
              this.showClearConfirm = false;
              this.onExportBackup();
            })
          Button('从文件恢复')
            .layoutWeight(1).height(42).borderRadius(10).fontSize(13)
            .fontColor(this.t.text1).backgroundColor(this.t.subtle)
            .enabled(!this.backupBusy && !this.dataBusy)
            .onClick(() => {
              this.showClearConfirm = false;
              this.onSelectBackup();
            })
        }
        .width('100%')

        if (this.backupMessage.length > 0) {
          Text(this.backupMessage).width('100%').fontSize(12).fontColor(this.t.text2)
        }

        if (this.pendingBackup) {
          Column({ space: 8 }) {
            Text(`备份日期 ${this.pendingBackup.dateLabel} · ${this.pendingBackup.recordCount} 条记录 · ${this.pendingBackup.photoCount} 张照片`)
              .width('100%').fontSize(13).fontColor(this.t.text1)
            Text('恢复将覆盖本机全部记录和照片，包括备份后新增或修改的数据。')
              .width('100%').fontSize(12).fontColor(this.t.dangerInk)
            Row({ space: 10 }) {
              Button('取消')
                .layoutWeight(1).height(40).borderRadius(10).fontSize(13)
                .fontColor(this.t.text1).backgroundColor(this.t.surface)
                .enabled(!this.backupBusy)
                .onClick(() => { this.onCancelBackupRestore(); })
              Button('确认覆盖并恢复')
                .layoutWeight(1).height(40).borderRadius(10).fontSize(13)
                .fontColor('#FFFFFF').backgroundColor(this.t.dangerInk)
                .enabled(!this.backupBusy)
                .onClick(() => { this.onConfirmBackupRestore(); })
            }
            .width('100%')
          }
          .width('100%').padding(12).borderRadius(12).backgroundColor(this.t.dangerSoft)
        }

        Button('清空全部数据')
          .width('100%').height(42).borderRadius(10).fontSize(13)
          .fontColor(this.t.dangerInk).backgroundColor(this.t.dangerSoft)
          .enabled(!this.backupBusy && !this.dataBusy && !this.dataReadError)
          .onClick(() => {
            this.onCancelBackupRestore();
            this.showClearConfirm = true;
          })

        if (this.showClearConfirm) {
          Column({ space: 8 }) {
            Text('将删除全部好物、订阅、保鲜记录及本机沙箱照片，不可撤销。')
              .fontSize(12).fontColor(this.t.dangerInk)
            Button('确认彻底清空')
              .width('100%').height(40).borderRadius(10).fontSize(13)
              .fontColor('#FFFFFF').backgroundColor(this.t.dangerInk)
              .enabled(!this.backupBusy && !this.dataBusy)
              .onClick(() => {
                this.showClearConfirm = false;
                this.onClearAll();
              })
          }
          .width('100%').padding(12).backgroundColor(this.t.dangerSoft).borderRadius(12)
        }

        Column({ space: 6 }) {
          Row() {
            Text('零权限 · 纯离线承诺').fontSize(13).fontWeight(FontWeight.Medium).fontColor(this.t.text1)
            Text('查看完整《隐私声明》')
              .fontSize(12).fontColor(this.t.brandInk)
              .onClick(() => { this.onOpenPrivacy(); })
          }
          .width('100%').justifyContent(FlexAlign.SpaceBetween)

          Text('拾物记不申请联网、定位、相册或相机权限；所有记录与压缩照片仅存于本机应用私有沙箱。卸载应用时，系统会自动清空全部记录与图片，不留任何残留。')
            .fontSize(12).fontColor(this.t.text2).lineHeight(18)
        }
        .width('100%').padding(12).backgroundColor(this.t.subtle).borderRadius(12).alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 8, bottom: this.bottomAvoidVp + 36 })
    }
    .align(Alignment.Top)
    .width('100%')
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }
}

@Component
export struct PrivacyPolicyDialog {
  @Prop t: ThemeTokens;
  onDismiss: () => void = () => {};

  build() {
    Column() {
      Column({ space: 12 }) {
        Text('拾物记 · 隐私声明与用户须知')
          .fontSize(17).fontWeight(FontWeight.Medium).fontColor(this.t.text1).width('100%')
        Scroll() {
          Text('1. 零数据收集\n拾物记为纯本地离线工具，不接入任何网络服务器、第三方统计 SDK 或广告组件，不收集、不传输、不共享任何个人身份或设备信息。\n\n2. 零敏感权限\n本应用不申请网络、定位、联系人、麦克风、相册读取或相机权限。当您主动选择“拍照记录”或“从相册选图”时，仅调用鸿蒙系统托管的安全选择器（CameraPicker / PhotoViewPicker），应用仅接收您本次主动选定的单张图片副本。\n\n3. 本地存储与彻底清除\n您的所有台账记录与压缩图片均仅存于本机应用私有沙箱目录。您可随时在“设置”中一键清空全部本地记录与照片；卸载应用时，系统将自动删除全部私有数据，不留任何残留。\n\n4. 数据备份责任\n您可通过“设置-导出备份文件”保存包含记录和照片的备份。换机或卸载前，请把文件保存到能在新设备上访问的位置。')
            .fontSize(13).fontColor(this.t.text2).lineHeight(21).padding({ right: 10 })
        }
        .height(300).align(Alignment.Top).width('100%')

        Button('我已阅读')
          .width('100%').height(42).borderRadius(12).fontSize(14)
          .fontColor(this.t.brandOnSolid).backgroundColor(this.t.brand)
          .onClick(() => { this.onDismiss(); })
      }
      .width('88%').padding(22).backgroundColor(this.t.surface).borderRadius(20)
    }
    .width('100%').height('100%').backgroundColor('#8014100C').justifyContent(FlexAlign.Center)
  }
}
