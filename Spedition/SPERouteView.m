//
//  SPERouteView.m
//  Spedition
//
//  Created by Hanzzo on 20.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPERouteView.h"
#import "SPENode.h"

@implementation SPERouteView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = [UIColor clearColor];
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
                            NSForegroundColorAttributeName: [UIColor redColor]};


    NSMutableArray *routeArr = [[NSMutableArray alloc] init];
    for(SPENode *n in self.route)
        [routeArr addObject:n.name];

    [[routeArr componentsJoinedByString:@" -> "] drawInRect:rect withAttributes:attrs];

    int a = 0;
    CGFloat xStart, yStart, xEnd, yEnd;
    for(SPENode *n in self.route)
    {
        if(a++ == 0)
        {
            xStart = n.xCoord;
            yStart = n.yCoord;
        }
        else
        {
            xEnd = n.xCoord;
            yEnd = n.yCoord;

            CGContextRef context = UIGraphicsGetCurrentContext();
            CGContextSetStrokeColorWithColor(context, [UIColor blackColor].CGColor);
            CGContextSetLineWidth(context, 3.0);

            CGFloat dash[] = {0.1, 4.0};
            CGContextSetLineCap(context, kCGLineCapRound);
            CGContextSetLineDash(context, 0.0, dash, 2);
            CGContextMoveToPoint(context, xStart, yStart); //start at this point
            CGContextAddLineToPoint(context, xEnd, yEnd); //draw to this point
            CGContextStrokePath(context);

            xStart = xEnd;
            yStart = yEnd;

        }

    }

}


@end
