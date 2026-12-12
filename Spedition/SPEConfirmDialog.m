//
//  SPEConfirmDialog.m
//  Spedition
//
//  Created by Hanzzo on 12.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEConfirmDialog.h"
#import "SPEConstants.h"

#define CONFIRM_DIALOG_BUTTON_PAD   30.0

@implementation SPEConfirmDialog

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.backgroundColor = UI_COLOR_BG;
        self.layer.borderWidth = 1.0;
        self.layer.cornerRadius = UI_BUTTON_RADIUS;
        self.layer.borderColor = UI_COLOR_FG.CGColor;
        self.layer.shadowOffset = CGSizeMake(-7, 10);
        self.layer.shadowRadius = 5;
        self.layer.shadowOpacity = 0.6;
        self.layer.shadowPath = [UIBezierPath bezierPathWithRect:self.bounds].CGPath;

        [self addSubview:self.message];
        [self addSubview:self.yesButton];
        [self addSubview:self.noButton];
    }
    return self;
}

-(UILabel *)message
{
    if(!_message)
    {
        _message = [[UILabel alloc] initWithFrame:CGRectMake(0, 5, self.frame.size.width, 20)];
        _message.textColor = UI_COLOR_FG;
        _message.textAlignment = NSTextAlignmentCenter;
        _message.font = UI_CONTRACT_FONT15;
    }
    return _message;
}

-(UIButton *)yesButton
{
    if(!_yesButton)
    {
        _yesButton = [[UIButton alloc] initWithFrame:CGRectMake(
                                                                CONFIRM_DIALOG_BUTTON_PAD,
                                                                40,
                                                                self.frame.size.width/2-CONFIRM_DIALOG_BUTTON_PAD*2,
                                                                35)];

        [_yesButton setTitleColor:UI_COLOR_FG forState:UIControlStateNormal];
        [_yesButton setTitle:R_YES forState:UIControlStateNormal];
        [_yesButton.titleLabel setTextAlignment:NSTextAlignmentCenter];
        _yesButton.layer.borderColor = UI_COLOR_FG.CGColor;
        _yesButton.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        _yesButton.layer.cornerRadius = UI_BUTTON_RADIUS;
        [_yesButton.titleLabel setFont:UI_CONTRACT_FONT15];
        [_yesButton setBackgroundImage:[UIImage imageNamed:@"black"] forState:UIControlStateHighlighted];
        [_yesButton setTitleColor:UI_COLOR_BG forState:UIControlStateHighlighted];
        [_yesButton setClipsToBounds:YES];

    }
    return _yesButton;
}

-(UIButton *)noButton
{
    if(!_noButton)
    {
        _noButton = [[UIButton alloc] initWithFrame:CGRectMake(
                                                               self.frame.size.width/2+CONFIRM_DIALOG_BUTTON_PAD,
                                                               40,
                                                               self.frame.size.width/2-CONFIRM_DIALOG_BUTTON_PAD*2,
                                                               35)];

        [_noButton setTitleColor:UI_COLOR_FG forState:UIControlStateNormal];
        [_noButton setTitle:R_NO forState:UIControlStateNormal];
        [_noButton.titleLabel setTextAlignment:NSTextAlignmentCenter];
        _noButton.layer.borderColor = UI_COLOR_FG.CGColor;
        _noButton.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        _noButton.layer.cornerRadius = UI_BUTTON_RADIUS;
        [_noButton.titleLabel setFont:UI_CONTRACT_FONT15];
        [_noButton setBackgroundImage:[UIImage imageNamed:@"black"] forState:UIControlStateHighlighted];
        [_noButton setTitleColor:UI_COLOR_BG forState:UIControlStateHighlighted];
        [_noButton setClipsToBounds:YES];
    }
    return _noButton;
}


/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect
{
    // Drawing code
}
*/

@end
