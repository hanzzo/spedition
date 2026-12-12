//
//  SPERoundsLeftView.m
//  Spedition
//
//  Created by Hanzzo on 7.5.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPERoundsLeftView.h"
#import "SPEConstants.h"

@implementation SPERoundsLeftView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
        self.backgroundColor = [UIColor clearColor];

        // Determine our start and stop angles for the arc (in radians)
        _startAngle = M_PI * 1.5;
        _endAngle = _startAngle + (M_PI * 2);

        _valueLabel = [[UILabel alloc] initWithFrame:CGRectMake(0.0, 0.0, frame.size.width, frame.size.height)];
        _valueLabel.textAlignment = NSTextAlignmentCenter;
        _valueLabel.font = UI_CONTRACT_FONT10;
        [self addSubview:_valueLabel];


    }
    return self;
}

- (void)drawRect:(CGRect)rect
{

    UIBezierPath* bezierPath = [UIBezierPath bezierPath];
    UIBezierPath* bezierPathBG = [UIBezierPath bezierPath];

    // Create bg
    [bezierPathBG addArcWithCenter:CGPointMake(rect.size.width / 2, rect.size.height / 2)
                          radius:rect.size.height/2 - 5
                      startAngle:_startAngle
                        endAngle:_endAngle
                       clockwise:YES];


    bezierPathBG.lineWidth = 2;
    [[UIColor colorWithRed:223/255.0f green:223/255.0f blue:223/255.0f alpha:1.0f] setStroke]; //UIColor * color = [UIColor colorWithRed:223/255.0f green:223/255.0f blue:223/255.0f alpha:1.0f];
    [bezierPathBG stroke];

    // Create value arc
    [bezierPath addArcWithCenter:CGPointMake(rect.size.width / 2, rect.size.height / 2)
                          radius:rect.size.height/2 - 5
                      startAngle:_startAngle
                        endAngle:(_endAngle - _startAngle) * (_percent / 100.0) + _startAngle
                       clockwise:YES];

    bezierPath.lineWidth = 2;

    if(_percent < 35.0)
    {
        [[UIColor redColor] setStroke];
        self.valueLabel.textColor = [UIColor redColor];
    }
    else if(_percent < 60.0)
    {
        [[UIColor colorWithRed:249/255.0f green:153/255.0f blue:47/255.0f alpha:1.0f] setStroke];
        self.valueLabel.textColor =[UIColor colorWithRed:249/255.0f green:153/255.0f blue:47/255.0f alpha:1.0f] ;
        //UIColor * color = [UIColor colorWithRed:249/255.0f green:153/255.0f blue:47/255.0f alpha:1.0f];
    }
    else
    {
        [[UIColor colorWithRed:29/255.0f green:132/255.0f blue:21/255.0f alpha:1.0f] setStroke];
        self.valueLabel.textColor =[UIColor colorWithRed:29/255.0f green:132/255.0f blue:21/255.0f alpha:1.0f] ;
    }

    [bezierPath stroke];

    // Text value
    //self.valueLabel.text = [NSString stringWithFormat:@"%d", (int)(self.percent * (GE_CONTRACT_ROUNDS/100))];

}

@end
