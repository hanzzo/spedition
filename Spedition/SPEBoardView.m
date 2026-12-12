//
//  SPEBoardView.m
//  Spedition
//
//  Created by Hanzzo on 3.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEBoardView.h"

@implementation SPEBoardView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        // Initialization code
    }
    return self;
}


- (void)slideAwayInDirection:(SlideDirection)direction
{
    if(self.isVisible)
    {
        CGFloat f = (direction == right? UI_BOARD_SLIDE_AWAY_OFFSET : -UI_BOARD_SLIDE_AWAY_OFFSET);
        [UIView beginAnimations:@"MoveOut" context:nil];
        [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
        [UIView setAnimationDuration:UI_BOARD_SLIDE_DURATION];
        self.frame = CGRectMake(self.frame.origin.x + f, self.frame.origin.y, self.frame.size.width, self.frame.size.height);
        [UIView commitAnimations];

        self.isVisible = NO;

    }
}

- (void)slideInFromDirection:(SlideDirection)direction
{
    if(!self.isVisible)
    {
        CGFloat f = (direction == right? UI_BOARD_SLIDE_AWAY_OFFSET : -UI_BOARD_SLIDE_AWAY_OFFSET);
        [UIView beginAnimations:@"MoveIn" context:nil];
        [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
        [UIView setAnimationDuration:UI_BOARD_SLIDE_DURATION];
        self.frame = CGRectMake(self.frame.origin.x - f, self.frame.origin.y, self.frame.size.width, self.frame.size.height);
        [UIView commitAnimations];

        self.isVisible = YES;
    }
}

- (void)togglePutAside //InDirection:(SlideDirection)direction
{

    //CGFloat f = self.isPutAside? (-self.frame.size.width +3) : (self.frame.size.width -3);
    CGFloat f = self.isPutAside? (-1*(UI_BOARD_WIDTH)-UI_CONTRACT_CARD_PADDING/2) : (+UI_BOARD_WIDTH+UI_CONTRACT_CARD_PADDING/2);

    [UIView beginAnimations:@"putaside" context:nil];
    [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
    [UIView setAnimationDuration:UI_BOARD_SLIDE_DURATION];
    self.frame = CGRectMake(self.frame.origin.x + f, self.frame.origin.y, self.frame.size.width, self.frame.size.height);
    [UIView commitAnimations];

    self.isPutAside = !self.isPutAside;


}


@end
