//
//  SPEHideBoard.m
//  Spedition
//
//  Created by Hanzzo on 18.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEHideBoard.h"

@implementation SPEHideBoard

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        // Initialization code
        //self.backgroundColor = [UIColor cyanColor];
        self.clipsToBounds = YES;

        self.hideButton = [[UIButton alloc] initWithFrame:CGRectMake(frame.size.width/2, 0, frame.size.width, frame.size.height)];
        [self.hideButton setTitleColor:UI_COLOR_BG forState:UIControlStateNormal];
        [self.hideButton setTitleColor:UI_COLOR_FG forState:UIControlStateHighlighted];
        [self.hideButton setBackgroundColor: UI_COLOR_FG];
        [self.hideButton setTitle:@"▶︎    " forState:UIControlStateNormal];
        self.isPutAside = NO;
        [self.hideButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR forState:UIControlStateHighlighted];
        [self.hideButton setClipsToBounds:YES];
        [self.hideButton.titleLabel setFont:UI_CONTRACT_FONT10];
        [self.hideButton.layer setCornerRadius:frame.size.width/2];
        [self.hideButton.titleLabel setTextAlignment:NSTextAlignmentLeft];
        [self addSubview:self.hideButton];
    }
    return self;
}



@end
