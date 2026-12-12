//
//  SPEBaloonView.m
//  Spedition
//
//  Created by Hanzzo on 28.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEBaloonView.h"

@implementation SPEBaloonView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = [UIColor clearColor];
        self.userInteractionEnabled = NO;
        [self addSubview:self.textLabel];
    }
    return self;
}

- (UILabel*)textLabel
{
    if(!_textLabel)
    {
//        _textLabel = [[UILabel alloc] initWithFrame:CGRectMake(
//                                                               50,
//                                                               50,
//                                                               UI_BALOON_MESSAGE_WIDTH-150,
//                                                               UI_BALOON_MESSAGE_HEIGHT-100)];
        _textLabel = [[UILabel alloc] initWithFrame:CGRectZero];
        _textLabel.textAlignment = NSTextAlignmentCenter;
        _textLabel.font = UI_BALOON_MESSAGE_FONT;
        _textLabel.textColor =  [UIColor blackColor];
        _textLabel.numberOfLines = 2;

    }
    return _textLabel;
}


- (void)drawRect:(CGRect)rect
{
    // Draw "baloon"

    //self.frame = CGRectMake(self.frame.origin.x + shiftRight, self.frame.origin.y, self.frame.size.width, self.frame.size.height);

    [self.textLabel setFrame: CGRectMake(self.bounds.origin.x - self.bounds.size.height/6, self.bounds.origin.y, self.bounds.size.width, self.bounds.size.height)];

    CGRect  baloonRect = CGRectMake(0, 0, rect.size.width, rect.size.height);
    int w = baloonRect.size.width-150;
    int h = baloonRect.size.height-100;
    int x1 = baloonRect.origin.x+50;
    int y1 = baloonRect.origin.y+50;

    int x2,x3,x3L;
    int y2,y3,y4,y5;

    x2 = x1 + w;
    x3 = x2 + h/3; x3L = x1 - h/3;
    y2 = y1 + h/3;
    y3 = y2 + h/6;
    y4 = y3 + h/6;
    y5 = y4 + h/3;

    UIBezierPath *baloonPath = [[UIBezierPath alloc] init];

    //sharp corners
    //    [baloonPath moveToPoint:CGPointMake(x1, y1)]; //
    //    [baloonPath addLineToPoint:CGPointMake(x2, y1)];//
    //    [baloonPath addLineToPoint:CGPointMake(x2, y2)];//
    //    [baloonPath addLineToPoint:CGPointMake(x3, y3)];//
    //    [baloonPath addLineToPoint:CGPointMake(x2, y4)];//
    //    [baloonPath addLineToPoint:CGPointMake(x2, y5)];
    //    [baloonPath addLineToPoint:CGPointMake(x1, y5)];

    if(!self.isRight)
    {

        [baloonPath moveToPoint:CGPointMake(x1+h/3, y1)];
        [baloonPath addLineToPoint:CGPointMake(x2-h/3, y1)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x2, y2) controlPoint:CGPointMake(x2, y1)];
        [baloonPath addLineToPoint:CGPointMake(x3, y3)];
        [baloonPath addLineToPoint:CGPointMake(x2, y4)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x2-h/3, y5) controlPoint:CGPointMake(x2, y5)];
        [baloonPath addLineToPoint:CGPointMake(x1+h/3, y5)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x1, y4) controlPoint:CGPointMake(x1, y5)];
        [baloonPath addLineToPoint:CGPointMake(x1, y2)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x1+h/3, y1) controlPoint:CGPointMake(x1, y1)];
        [baloonPath closePath];
    }
    else
    {
        
        [baloonPath moveToPoint:CGPointMake(x1+h/3, y1)];
        [baloonPath addLineToPoint:CGPointMake(x2-h/3, y1)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x2, y2) controlPoint:CGPointMake(x2, y1)];
        [baloonPath addLineToPoint:CGPointMake(x2, y4)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x2-h/3, y5) controlPoint:CGPointMake(x2, y5)];
        [baloonPath addLineToPoint:CGPointMake(x1+h/3, y5)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x1, y4) controlPoint:CGPointMake(x1, y5)];
        [baloonPath addLineToPoint:CGPointMake(x3L, y3)];
        [baloonPath addLineToPoint:CGPointMake(x1, y2)];
        [baloonPath addQuadCurveToPoint:CGPointMake(x1+h/3, y1) controlPoint:CGPointMake(x1, y1)];
        [baloonPath closePath];
    }



    [[UIColor blackColor] setStroke];
    baloonPath.lineWidth = 15;
    [baloonPath stroke];
    [[[UIColor whiteColor] colorWithAlphaComponent:UI_BALOON_MESSAGE_ALPHA] setFill];
    [baloonPath fill];

}


@end
