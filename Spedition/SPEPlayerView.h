//
//  SPEPlayerView.h
//  Spedition
//
//  Created by Hanzzo on 24.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEPlayer.h"
#import "SPEContractBoardView.h"

@interface SPEPlayerView : SPEBoardView

@property SPEPlayer *player;

@property (nonatomic) UIImageView *truckView;
@property (nonatomic) UILabel *capacityLabel;
@property (nonatomic) UILabel *moneyLabel;
@property (nonatomic) UILabel *nameLabel;
@property (nonatomic) UIButton *buyButton;
@property (nonatomic) NSUInteger queueIndex;
@property (nonatomic) CurrencyCode currencyCode;

-(id)initWithFrame:(CGRect)frame withPlayer:(SPEPlayer*)player withCurrencyCode:(CurrencyCode)currency;
-(void)moveUp;
-(void)moveDownBy:(NSUInteger)totalPlayers;


@end
