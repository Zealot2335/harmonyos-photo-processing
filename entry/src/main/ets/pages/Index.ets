import picker from '@ohos.file.picker';
import fs from '@ohos.file.fs';
import image from '@ohos.multimedia.image';
import common from '@ohos.app.ability.common';

@Entry
@Component
struct Index {
  @State pixelMap: image.PixelMap | undefined = undefined;

  async selectImage() {
    try {
      const photoSelectOptions = new picker.PhotoSelectOptions();
      photoSelectOptions.MIMEType = picker.PhotoViewMIMETypes.IMAGE_TYPE;
      photoSelectOptions.maxSelectNumber = 1;
      const photoViewPicker = new picker.PhotoViewPicker();
      const photoSelectResult = await photoViewPicker.select(photoSelectOptions);
      if (photoSelectResult.photoUris.length > 0) {
        const uri = photoSelectResult.photoUris[0];
        await this.loadPixelMap(uri);
      }
    } catch (err) {
      console.error('Select image failed', err);
    }
  }

  async loadPixelMap(uri: string) {
    try {
      const file = fs.openSync(uri, fs.OpenMode.READ_ONLY);
      const imageSource = image.createImageSource(file.fd);
      const pixelMap = await imageSource.createPixelMap({ editable: true });
      this.pixelMap = pixelMap;
      fs.closeSync(file);
    } catch (err) {
      console.error('Load pixel map failed', err);
    }
  }

  async applyGrayscale() {
    if (!this.pixelMap) return;
    try {
      const bufferSize = this.pixelMap.getPixelBytesNumber();
      const buffer = new ArrayBuffer(bufferSize);
      await this.pixelMap.readPixelsToBuffer(buffer);
      const data = new Uint8Array(buffer);
      
      for (let i = 0; i < data.length; i += 4) {
        const r = data[i];
        const g = data[i + 1];
        const b = data[i + 2];
        const gray = 0.299 * r + 0.587 * g + 0.114 * b;
        data[i] = gray;
        data[i + 1] = gray;
        data[i + 2] = gray;
      }
      
      await this.pixelMap.writeBufferToPixels(buffer);
      this.refreshImage();
    } catch (err) {
      console.error('Apply grayscale failed', err);
    }
  }

  async rotateImage() {
     if (!this.pixelMap) return;
     try {
       await this.pixelMap.rotate(90);
       this.refreshImage();
     } catch (err) {
        console.error('Rotate failed', err);
     }
  }

  refreshImage() {
     const temp = this.pixelMap;
     this.pixelMap = undefined;
     setTimeout(() => {
        this.pixelMap = temp;
     }, 10);
  }

  build() {
    Column() {
      Row() {
        Button('选择图片')
          .onClick(() => {
            this.selectImage();
          })
          .margin(5)
        
        Button('黑白')
          .onClick(() => {
            this.applyGrayscale();
          })
          .margin(5)
          .enabled(this.pixelMap !== undefined)

        Button('旋转')
          .onClick(() => {
            this.rotateImage();
          })
          .margin(5)
          .enabled(this.pixelMap !== undefined)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding(10)

      if (this.pixelMap) {
        Image(this.pixelMap)
          .objectFit(ImageFit.Contain)
          .width('100%')
          .layoutWeight(1)
          .margin(10)
      } else {
        Column() {
          Text('请选择一张图片')
            .fontSize(20)
            .fontColor(Color.Gray)
        }
        .width('100%')
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      }
    }
    .height('100%')
    .width('100%')
  }
}