//
//  SPESwapBoard.m
//  Spedition
//
//  Created by Hanzzo on 4.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPESwapBoard.h"

@implementation SPESwapBoard

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        // Initialization code

        self.swapButton = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, frame.size.width, frame.size.height)];

        [self.swapButton setTitleColor:UI_COLOR_BG forState:UIControlStateNormal];
        [self.swapButton setTitleColor:UI_COLOR_FG forState:UIControlStateHighlighted];
        [self.swapButton setBackgroundColor: UI_COLOR_FG];
        [self.swapButton setTitle:@"⇄" forState:UIControlStateNormal];
        [self.swapButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR forState:UIControlStateHighlighted];
        [self.swapButton setClipsToBounds:YES];
        [self.swapButton.titleLabel setFont:UI_CONTRACT_FONT18];

        [self.swapButton.layer setCornerRadius:frame.size.width/2];


        [self addSubview:self.swapButton];
    }
    return self;
}


@end
