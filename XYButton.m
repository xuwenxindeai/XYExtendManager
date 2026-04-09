//
//  XYButton.m
//  XYExtendManager
//
//  Created by XLee on 2018/5/20.
//

#import "XYButton.h"

@interface XYButton ()

@property(nonatomic, copy, nullable)void(^addTarget)(XYButton *);

@end

@implementation XYButton

- (id)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    
    self.expandCofficient = .8;
    
    [self addTarget:self
             action:@selector(targetClick)
   forControlEvents:UIControlEventTouchUpInside];
    
    return self;
}

- (BOOL)pointInside:(CGPoint)point withEvent:(UIEvent *)event {
    
    CGRect bounds = self.bounds;
    bounds = CGRectInset(bounds,
                         -self.expandCofficient*bounds.size.width,
                         -self.expandCofficient*bounds.size.height);
    
    return CGRectContainsPoint(bounds, point);
}

- (void)addTarget:(void (^)(XYButton * _Nonnull))target {
    
    self.addTarget = target;
}

- (void)targetClick {
   
    !self.addTarget?:self.addTarget(self);
}

@end
