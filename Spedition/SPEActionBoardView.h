//
//  SPEActionBoardView.h
//  Spedition
//
//  Created by Hanzzo on 27.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEContractBoardView.h"

@interface SPEActionBoardView : SPEBoardView //UIView //SPEContractBoardView
@property (nonatomic) UIView* buttonContainer;
@property (nonatomic) UIButton* rollDiceButton;
@property (nonatomic) UIButton* endTurnButton;

//localization
#define R_ROLL NSLocalizedStringFromTable(@"R_ROLL",@"SPEActionBoardView",@"Roll -- Caption of the roll button")

#define R_END_TURN NSLocalizedStringFromTable(@"R_END_TURN",@"SPEActionBoardView",@"End turn -- Caption of the End turn button")


@end
