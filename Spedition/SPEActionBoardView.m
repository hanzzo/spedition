//
//  SPEActionBoardView.m
//  Spedition
//
//  Created by Hanzzo on 27.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEActionBoardView.h"
#import "SPEConstants.h"

@implementation SPEActionBoardView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        [self addSubview: self.buttonContainer];
        //self.backgroundColor = [UIColor cyanColor];

        [self.buttonContainer addSubview:self.rollDiceButton];
    }
    return self;
}

- (UIView*)buttonContainer
{
    if(!_buttonContainer)
    {
        _buttonContainer = [[UIView alloc] initWithFrame:self.bounds];
        _buttonContainer.backgroundColor =  [UIColor clearColor]; 
    }
    return _buttonContainer;
}

- (UIButton *)rollDiceButton
{
    if(!_rollDiceButton)
    {
        //_rollDiceButton = [[UIButton alloc] initWithFrame:self.bounds];
        _rollDiceButton = [[UIButton alloc] initWithFrame:CGRectMake(self.bounds.size.width - UI_ACTION_BUTTON_WIDTH, 0, UI_ACTION_BUTTON_WIDTH, UI_ACTION_BUTTON_WIDTH)];

        _rollDiceButton.layer.cornerRadius = UI_ACTION_BUTTON_WIDTH/2;
        _rollDiceButton.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        _rollDiceButton.layer.borderColor = UI_COLOR_FG.CGColor;
        _rollDiceButton.clipsToBounds = YES;
        _rollDiceButton.backgroundColor = UI_COLOR_BG; // [UI_COLOR_BG colorWithAlphaComponent:UI_BOARD_BG_ALPHA];
        [_rollDiceButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR_INV forState:UIControlStateHighlighted];
        //[_rollDiceButton setTitle:R_ROLL forState:UIControlStateNormal];
        [_rollDiceButton setTitle:@"🎲" forState:UIControlStateNormal];
        _rollDiceButton.titleLabel.font = UI_ACTION_BUTTON_FONT;
        [_rollDiceButton setTitleColor:UI_COLOR_FG forState:UIControlStateNormal];
        [_rollDiceButton setTitleColor:UI_COLOR_BG forState:UIControlStateHighlighted];

    }
    return _rollDiceButton;

}

- (UIButton *)endTurnButton
{
    if(!_endTurnButton)
    {
        //_endTurnButton = [[UIButton alloc] initWithFrame:self.bounds];
        _endTurnButton = [[UIButton alloc] initWithFrame:CGRectMake(self.bounds.size.width - UI_ACTION_BUTTON_WIDTH, 0, UI_ACTION_BUTTON_WIDTH, UI_ACTION_BUTTON_WIDTH)];
        _endTurnButton.layer.cornerRadius = UI_ACTION_BUTTON_WIDTH/2;
        _endTurnButton.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        //_endTurnButton.layer.borderColor = UI_COLOR_FG.CGColor;
        _endTurnButton.layer.borderColor = UI_COLOR_FG.CGColor;
        //_endTurnButton.backgroundColor = UI_COLOR_BG;
        _endTurnButton.backgroundColor = UI_COLOR_BG;
        //[_endTurnButton setTitle:R_END_TURN forState:UIControlStateNormal];
        [_endTurnButton setTitle:@"✓" forState:UIControlStateNormal];
        [_endTurnButton setBackgroundImage:UI_BUTTON_PRESSED_COLOR_INV forState:UIControlStateHighlighted];
        _endTurnButton.clipsToBounds = YES;
        _endTurnButton.titleLabel.font = UI_ACTION_BUTTON_FONT;
        [_endTurnButton setTitleColor:UI_COLOR_FG forState:UIControlStateNormal];
        [_endTurnButton setTitleColor:UI_COLOR_BG forState:UIControlStateHighlighted];
    }
    return _endTurnButton;

}



@end
