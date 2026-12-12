//
//  SPEBoardViewController.h
//  Spedition
//
//  Created by Hanzzo on 20.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPENode.h"
#import "SPEConstants.h"
#import "SPENodeView.h"
#import "SPEPlayerView.h"
#import "SPEDebugView.h"
#import "SPEMapView.h"
#import "SPEGameEngine.h"
#import "SPEContractCardView.h"
#import "SPETools.h"
#import "SPEOfferedContractsView.h"
#import "SPEMyContractsView.h"
#import "SPEActionBoardView.h"
#import "SPEContractBoardView.h"
#import "SPEBaloonView.h"
#import "SPESwapBoard.h"
#import "SPEConfirmDialog.h"
#import "SPESettingsViewController.h"
#import "SPELogView.h"
#import "SPEHideBoard.h"
#import "SPEAuctionView.h"

#import "SPEPlayerLayer.h"

@interface SPEBoardViewController : UIViewController
@property (nonatomic) SPEGameEngine *game;

@property (nonatomic) SPEMapView *map;
@property (nonatomic) SPEOfferedContractsView *offersView;
@property (nonatomic) SPEAuctionView *auctionView;

@property (nonatomic) SPEMyContractsView *myContractsView1;
@property (nonatomic) SPEMyContractsView *myContractsView2;
@property (nonatomic) SPEMyContractsView *myContractsView3;
@property (nonatomic) SPEMyContractsView *myContractsView4;

@property (nonatomic) SPEPlayerView *playerInfo1;
@property (nonatomic) SPEPlayerView *playerInfo2;
@property (nonatomic) SPEPlayerView *playerInfo3;
@property (nonatomic) SPEPlayerView *playerInfo4;
@property (nonatomic) SPEConfirmDialog *confirmDialog;
@property (nonatomic) UIView* dim;

//@property (nonatomic) SPESwapBoard* swapBoard1;
//@property (nonatomic) SPESwapBoard* swapBoard2;
//@property (nonatomic) SPEHideBoard* hideBoard1;
//@property (nonatomic) SPEHideBoard* hideBoard2;

@property (nonatomic) SPEActionBoardView *actionBoardView;

@property (nonatomic) SPEDebugView *debugView;
@property (nonatomic) SPELogView* logView;

#pragma mark ------------- localization --------------
#define R_QUIT NSLocalizedStringFromTable(@"R_QUIT",@"SPEBoardViewController",@"👈 Quit -- Caption of the quit button")
#define R_QUESTION_QUIT_GAME NSLocalizedStringFromTable(@"R_QUESTION_QUIT_GAME", @"SPEBoardViewController", @"Quit game? -- dialog question whn user taps quit game button")
#define R_ALERT_ALREADY_MOVED NSLocalizedStringFromTable(@"R_ALERT_ALREADY_MOVED", @"SPEBoardViewController", @"You already moved! -- toast message when user clicks node but already rolled dice")
#define R_ALERT_CANNOT_GO_TO NSLocalizedStringFromTable(@"R_ALERT_CANNOT_GO_TO", @"SPEBoardViewController", @"Cannot go to %@! -- when user clicks node where he cannot go to")
#define R_QUESTION_REPLACE NSLocalizedStringFromTable(@"R_QUESTION_REPLACE", @"SPEBoardViewController", @"Replace %@ with %@ for %@? -- when user clicks upgrade button")
#define R_VAN_4P NSLocalizedStringFromTable(@"R_VAN_4P", @"SPEBoardViewController", @"van -- as in 'Replace VAN with sth.'")
#define R_SMALL_TRAILER_4P NSLocalizedStringFromTable(@"R_SMALL_TRAILER_4P", @"SPEBoardViewController", @"small trailer -- as in 'Replace SMALL TRAILER with sth.'")
#define R_SMALL_TRAILER_7P NSLocalizedStringFromTable(@"R_SMALL_TRAILER_7P", @"SPEBoardViewController", @"small trailer -- as in 'Replace sth. with SMALL TRAILER'")
#define R_LARGE_TRAILER_7P NSLocalizedStringFromTable(@"R_LARGE_TRAILER_7P", @"SPEBoardViewController", @"large trailer -- as in 'Replace sth. with LARGE TRAILER'")
#define R_LARGE_TRAILER_7P NSLocalizedStringFromTable(@"R_LARGE_TRAILER_7P", @"SPEBoardViewController", @"large trailer -- as in 'Replace sth. with LARGE TRAILER'")
#define R_ALERT_NOT_ENOUGH_MONEY NSLocalizedStringFromTable(@"R_ALERT_NOT_ENOUGH_MONEY", @"SPEBoardViewController", @"Not enough money! -- when user do not have enough money to buy an upgrade")
#define R_ALERT_SELECT_DESTINATION  NSLocalizedStringFromTable(@"R_ALERT_SELECT_DESTINATION", @"SPEBoardViewController", @"Select destination! -- when user clicks roll button but hasnt selected destination")
#define R_ALERT_ROAD_CLOSED_NEAR NSLocalizedStringFromTable(@"R_ALERT_ROAD_CLOSED_NEAR",  @"SPEBoardViewController", @"Road closed near %@! -- log message when road is closed")
#define R_MSG_AI_IS_THINKING NSLocalizedStringFromTable(@"R_MSG_AI_IS_THINKING",  @"SPEBoardViewController", @"%@ is thinking -- log message when AI is thinking")
#define R_ALERT_AI_UPGRADED_VEHICLE NSLocalizedStringFromTable(@"R_ALERT_AI_UPGRADED_VEHICLE",  @"SPEBoardViewController", @"%@ upgraded vehicle! -- log message when AI ugrades vehicle")
#define R_MSG_X_TO_LOAD NSLocalizedStringFromTable(@"R_MSG_X_TO_LOAD", @"SPEBoardViewController",  @"%lu to load -- balloon message; how many load candidates are there")
#define R_MSG_X_TO_UNLOAD NSLocalizedStringFromTable(@"R_MSG_X_TO_UNLOAD",  @"SPEBoardViewController", @"%lu to unload -- balloon message; how many unload candidates are there")
#define R_ALERT_TOO_MUCH_CARGO NSLocalizedStringFromTable(@"R_ALERT_TOO_MUCH_CARGO",  @"SPEBoardViewController", @"Too much cargo! -- when user tries to load contract, but has not enough space in truck")

#define R_MSG_USER_ACQUIRED NSLocalizedStringFromTable(@"R_MSG_USER_ACQUIRED", @"SPEBoardViewController",  @"%@ acquired %@ → %@ -- log message after user acquired contract")
#define R_END_IS_NEAR NSLocalizedStringFromTable(@"R_END_IS_NEAR", @"SPEBoardViewController",  @"Game end is near!")
#define R_BONUS_DIE NSLocalizedStringFromTable(@"R_BONUS_DIE", @"SPEBoardViewController",  @"Bonus die!")

#define R_ALERT_IN_AUCTION  NSLocalizedStringFromTable(@"R_ALERT_IN_AUCTION", @"SPEBoardViewController",  @"Auction in progress!")

@end
