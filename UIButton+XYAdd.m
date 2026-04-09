//
//  UIButton+XYAdd.m
//  XYExtentUtil
//
//  Created by XLee on 2022/4/14.
//

#import "UIButton+XYAdd.h"

@implementation UIButton (XYAdd)

- (void)xy_horizontalCenterWithSpace:(CGFloat)space {
  
    UIImageView *imgView = self.imageView;
    UILabel *titleLabel = self.titleLabel;
    CGFloat imageHeight = imgView.intrinsicContentSize.height;
    CGFloat imageWidth  = imgView.intrinsicContentSize.width;
    CGFloat titleHeight = titleLabel.intrinsicContentSize.height;
    CGFloat titleWitdh  = titleLabel.intrinsicContentSize.width;
    CGFloat totalHeight = imageHeight + titleHeight + space;
    
    self.imageEdgeInsets = UIEdgeInsetsMake(-(totalHeight-imageHeight),
                                            0,
                                            0,
                                            -titleWitdh);
    self.titleEdgeInsets = UIEdgeInsetsMake(0,
                                            -imageWidth,
                                            -(totalHeight-titleHeight),
                                            0);

}

- (void)xy_verticalCenterWithSpace:(CGFloat)space isLeftImage:(BOOL)isLeftImage {
  
    UIImageView *imgView = self.imageView;
    UILabel *titleLabel = self.titleLabel;
    
    CGFloat imageWidth = imgView.intrinsicContentSize.width;
    CGFloat titleWitdh = titleLabel.intrinsicContentSize.width;
    CGFloat imageSpace = isLeftImage ? space * 0.5 : (space * 0.5 + titleWitdh);
    CGFloat titleSpace = isLeftImage ? space * 0.5 : (space * 0.5 + imageWidth);
  
    self.imageEdgeInsets = UIEdgeInsetsMake(0,
                                            isLeftImage?-imageSpace:imageSpace,
                                            0,
                                            isLeftImage?imageSpace:-imageSpace);
    self.titleEdgeInsets = UIEdgeInsetsMake(0,
                                            isLeftImage?titleSpace:-titleSpace,
                                            0,
                                            isLeftImage?-titleSpace:titleSpace);

}

@end
