//
//  SPEDebugView.m
//  Spedition
//
//  Created by Hanzzo on 20.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEDebugView.h"

@implementation SPEDebugView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = [UIColor blackColor];
        self.alpha = 0.6;
        self.userInteractionEnabled = NO;
    }
    return self;
}


// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
    UIFont *font = [UIFont boldSystemFontOfSize:12.0];
    NSDictionary *attrs = @{NSFontAttributeName: font,
                            NSForegroundColorAttributeName: [UIColor yellowColor]};


    [[NSString stringWithFormat:@"info: %@\nx1:%@ \ny1:%@\nscrollzoom:%@\nx2:%@ \ny2:%@\npoint1.x:%f\npoint1.y:%f\npoint2.x:%f\npoint2.y:%f",
      self.info, self.x1,self.y1,self.scrollZoom, self.x2,self.y2,self.point1.x,self.point2.y,self.point2.x,self.point2.y  ] drawInRect:CGRectMake(0,0,500,500) withAttributes:attrs];






}


@end
