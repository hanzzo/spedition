//
//  SPENodeView.m
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPENodeView.h"

@implementation SPENodeView


- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    return self;
}

- (instancetype)initWithNode:(SPENode *)node
{
    int d = node.isCity? 2 : 6; //:6
    self = [super initWithFrame:CGRectMake(
                                           (node.xCoord - MAP_NODEVIEW_SIZE/d) ,
                                           (node.yCoord - MAP_NODEVIEW_SIZE/d) ,
                                           MAP_NODEVIEW_SIZE/(d/2),
                                           MAP_NODEVIEW_SIZE/(d/2)
                                           )];
    if (self)
    {
        self.node = node;

        if(self.node.isCity)
        {
            self.image = [UIImage imageNamed:@"city2"];
            self.userInteractionEnabled = YES;
        }
        else
        {
            self.image = [UIImage imageNamed:@"road_dot"];
            //self.userInteractionEnabled = NO; //roads not clickable
        }
        self.backgroundColor = [UIColor clearColor];
    }
    return self;
}

// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{

    [self.image drawInRect:rect];


    //draw city ID
    if(self.node.isCity)
    {

        //NSString * language = [[NSLocale preferredLanguages] objectAtIndex:0];

        UIFont *cityFont;
        //if([language isEqualToString:@"ja"])
        //{
        //    cityFont =  [UIFont systemFontOfSize:9];
        //}
        //else
        //{
            cityFont =  [UIFont fontWithName:@"AmericanTypewriter" size:10.0];
        //}

        NSDictionary *attrs = @{NSFontAttributeName: cityFont,
                                NSForegroundColorAttributeName: [UIColor whiteColor]};

        CGSize mySize = [self.node.nodeId sizeWithAttributes:attrs];
        CGFloat pad = (rect.size.width - mySize.width)/2;
        CGFloat xOffset = pad>0.0? pad:0.0;

        CGFloat fontHeight = cityFont.pointSize;
        CGFloat yOffset = (rect.size.height - fontHeight) / 2.0;
        CGRect textRect = CGRectMake(xOffset, yOffset, rect.size.width, fontHeight);


        //if([language isEqualToString:@"ja"])
        //{
        //    [self.node.name drawInRect: textRect withAttributes:attrs];
        //}
        //else
        //{
            [self.node.nodeId drawInRect: textRect withAttributes:attrs];
        //}
    }
}


@end
