//
//  SPEPlayerView.m
//  Spedition
//
//  Created by Hanzzo on 24.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEPlayerView.h"
@implementation SPEPlayerView

-(id)initWithFrame:(CGRect)frame withPlayer:(SPEPlayer *)player withCurrencyCode:(CurrencyCode)currency
{
    self = [super initWithFrame:frame];

    if(self)
    {
        self.player = player;
        self.currencyCode = currency;
        self.backgroundColor = [self.player.color colorWithAlphaComponent:UI_PLAYER_BOARD_ACTIVE_ALPHA];
        self.layer.borderWidth = UI_BOARD_BORDER_WIDTH;
        self.layer.borderColor = UI_COLOR_FG.CGColor;

        [self addSubview:self.nameLabel];
        [self addSubview:self.moneyLabel];
        [self addSubview:self.truckView];
        [self addSubview:self.capacityLabel];
        if(!player.isAI) [self addSubview:self.buyButton];
    }
    return self;

}

-(void)moveUp
{
    self.queueIndex--;
}

-(void)moveDownBy:(NSUInteger)totalPlayers
{
    self.queueIndex = totalPlayers - 1;
}


-(void)setQueueIndex:(NSUInteger)queueIndex
{
    _queueIndex = queueIndex;

    if(queueIndex == 0)
    {
        self.alpha = 1.0;
        self.backgroundColor = [self.player.color colorWithAlphaComponent:UI_PLAYER_BOARD_ACTIVE_ALPHA];
        self.buyButton.hidden = NO;

    }
    else
    {
        self.alpha = UI_PLAYER_BOARD_INACTIVE_ALPHA;
        self.backgroundColor = [UIColor whiteColor];
        self.buyButton.hidden = YES;
        //self.backgroundColor = [self.player.color colorWithAlphaComponent:UI_PLAYER_BOARD_INACTIVE_ALPHA];
    }

    //setframe
    [UIView beginAnimations:@"MoveOut" context:nil];
    [UIView setAnimationCurve:UIViewAnimationCurveEaseInOut];
    [UIView setAnimationDuration:UI_PLAYER_BOARD_SLIDE_DURATION];

    CGRect rect = CGRectMake(
                             UI_CONTRACT_CARD_PADDING/2 - (self.isVisible?0.0:UI_BOARD_SLIDE_AWAY_OFFSET),
                             UI_PLAYER_BOARD_Y_OFFSET + queueIndex*UI_PLAYER_BOARD_HEIGHT+ queueIndex*UI_PLAYER_BOARD_PADDING,
                             UI_PLAYER_BOARD_WIDTH,
                             UI_PLAYER_BOARD_HEIGHT
                             );
    
    [self setFrame:rect];
    if(UI_USER_INTERFACE_IDIOM() != UIUserInterfaceIdiomPad && queueIndex != 0)
    {
        [self setAlpha:0.0];
    }

    [UIView commitAnimations];
}

- (UILabel *)nameLabel
{
    if(!_nameLabel)
    {
        _nameLabel = [[UILabel alloc] initWithFrame:CGRectMake(
                                                               UI_PLAYER_BOARD_NAME_X,
                                                               UI_PLAYER_BOARD_CONTENT_PAD,
                                                               UI_PLAYER_BOARD_NAME_WIDTH,
                                                               UI_PLAYER_BOARD_CONTENT_HEIGHT)];
        //_nameLabel.backgroundColor = [UIColor blueColor]; //[UIColor clearColor];
        _nameLabel.textAlignment = NSTextAlignmentCenter;
        _nameLabel.font = UI_PLAYER_BOARD_FONT;
        _nameLabel.textColor = UI_COLOR_FG;
        _nameLabel.text = self.player.name;
        _nameLabel.userInteractionEnabled = NO;
    }
    return _nameLabel;
}

- (UILabel *)moneyLabel
{
    if(!_moneyLabel)
    {
        _moneyLabel = [[UILabel alloc] initWithFrame:CGRectMake(
                                                                UI_PLAYER_BOARD_MONEY_X,
                                                                UI_PLAYER_BOARD_CONTENT_PAD,
                                                                UI_PLAYER_BOARD_MONEY_WIDTH,
                                                                UI_PLAYER_BOARD_CONTENT_HEIGHT)];
        //_moneyLabel.backgroundColor =  [UIColor whiteColor]; //[UIColor clearColor];
        _moneyLabel.textAlignment = NSTextAlignmentCenter;
        _moneyLabel.font = UI_PLAYER_BOARD_FONT;
        _moneyLabel.textColor = UI_COLOR_FG;
        _moneyLabel.userInteractionEnabled = NO;
    }
    return _moneyLabel;
}

- (UIImageView *)truckView
{
    if(!_truckView) _truckView = [[UIImageView alloc] initWithFrame:CGRectMake(
                                                                               UI_PLAYER_BOARD_TRUCK_X,
                                                                               UI_PLAYER_BOARD_CONTENT_PAD,
                                                                               UI_PLAYER_BOARD_TRUCK_WIDTH,
                                                                               UI_PLAYER_BOARD_CONTENT_HEIGHT)];
    //_truckView.backgroundColor = [UIColor cyanColor];
    _truckView.userInteractionEnabled = NO;
    return _truckView;

}

- (UILabel *)capacityLabel
{
    if(!_capacityLabel)
    {
        _capacityLabel = [[UILabel alloc] initWithFrame:CGRectMake(
                                                                   UI_PLAYER_BOARD_CAPA_X,
                                                                   UI_PLAYER_BOARD_CONTENT_PAD,
                                                                   UI_PLAYER_BOARD_CAPA_WIDTH,
                                                                   UI_PLAYER_BOARD_CONTENT_HEIGHT)];
        //_capacityLabel.backgroundColor = [UIColor orangeColor]; // [UIColor clearColor];
        _capacityLabel.textAlignment = NSTextAlignmentCenter;
        _capacityLabel.font = UI_PLAYER_BOARD_FONT;
        _capacityLabel.userInteractionEnabled = NO;
    }
    return _capacityLabel;
}

-(UIButton *)buyButton
{
    if(!_buyButton)
    {
        _buyButton = [[UIButton alloc] initWithFrame:CGRectMake(UI_PLAYER_BOARD_BUY_X,
                                                                UI_PLAYER_BOARD_CONTENT_PAD,
                                                                UI_PLAYER_BOARD_BUY_WIDTH,
                                                                UI_PLAYER_BOARD_CONTENT_HEIGHT)];
        _buyButton.layer.borderColor = UI_COLOR_FG.CGColor;
        _buyButton.layer.borderWidth = 1.0;
        _buyButton.layer.cornerRadius = 5.0;
        [_buyButton setTitle:@"↑" forState:UIControlStateNormal];
        [_buyButton setTitleColor:UI_COLOR_FG forState:UIControlStateNormal];
        [_buyButton setTitleColor:UI_COLOR_BG forState:UIControlStateHighlighted];
        [_buyButton setBackgroundImage:[UIImage imageNamed:@"black"] forState:UIControlStateHighlighted];
        [_buyButton setClipsToBounds:YES];

    }
    return _buyButton;
}

- (UIImage *)getTruckWithCargoImage
{

    NSString *imageName;
    switch(self.player.truckType)
    {
        case van:
            imageName = [NSString stringWithFormat:@"van%lu", (unsigned long)self.player.loadedCargo];
            break;
        case truck:
            imageName = [NSString stringWithFormat:@"truck%lu", (unsigned long)self.player.loadedCargo];
            break;
        case trailer:
            imageName = [NSString stringWithFormat:@"trailer%lu", (unsigned long)self.player.loadedCargo];
    }

    
    return [UIImage imageNamed: imageName];
    
}


- (void)drawRect:(CGRect)rect
{
    self.moneyLabel.text = [SPETools getMoneyStringFromInt:self.player.money withCurrency:self.currencyCode];
    self.capacityLabel.text = [NSString stringWithFormat:@"%lu/%lu", (unsigned long)self.player.loadedCargo, (unsigned long)self.player.capacity];
    self.truckView.image = [self getTruckWithCargoImage];
    if(self.player.truckType == trailer) self.buyButton.hidden = YES;
}


@end
