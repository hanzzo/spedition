//
//  SPEEnums.h
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>


#import "SPEConstants.h"
#import "SPEGameEngine.h"
#import "SPEPlayer.h"
#import "SPECustomer.h"
#import "SPENode.h"
#import "SPEContractCard.h"
#import "SPEGameSettings.h"

#define SAVE_FILENAME_BEST_SCORE    @"BestScore"
#define SAVE_FILENAME_SETTINGS      @"GameSettings"
#define SAVE_FILENAME_GAMESTATE     @"GameState"


@interface SPETools : NSObject

+ (void)saveGame:(SPEGameEngine*)game;
+ (SPEGameEngine*)loadGame;

+ (void)saveGameSettings:(SPEGameSettings*)gameSettings;
+ (SPEGameSettings*)loadGameSettings;

+ (void)saveBestScoreTable:(NSArray*)table;
+ (NSArray*)loadBestScoreTable;

+ (NSString *)getCargoStringForCount:(NSUInteger)count;
+ (NSString *)getCargoStringForCount:(NSUInteger)count includeWhite:(BOOL)white;

+ (NSString *)getMoneyStringFromInt:(NSUInteger)money withCurrency:(CurrencyCode)currencyCode;
+ (NSString *)getMoneyStringFromInt:(NSUInteger)money isAuction:(BOOL)auction withCurrency:(CurrencyCode)currencyCode;

+ (UIBezierPath *)getBezierPathForNodePath:(NSMutableArray *)path;
+ (UIBezierPath *)getBezierPathForNodePathInverted:(NSMutableArray *)path;
+ (UIBezierPath *)getBezierPathForNodePathInvertedCurved4:(NSMutableArray *)path;

+ (void)showToastInfoOnView:(UIView *)targetView withMessage:(NSString *)msg;
+ (void)showToastAlertOnView:(UIView *)targetView withFrame:(CGRect)rect withMessage:(NSString *)msg justOverlay:(BOOL)overlay isInfo:(BOOL)info;
+ (void)showToastAlertOnView:(UIView *)targetView withFrame:(CGRect)rect withMessage:(NSString *)msg;
+ (void)showToastAlertOnView:(UIView *)targetView withMessage:(NSString *)msg;



@end
