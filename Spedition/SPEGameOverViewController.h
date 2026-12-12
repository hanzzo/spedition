//
//  SPEGameOverViewController.h
//  Spedition
//
//  Created by Hanzzo on 18.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEPlayerView.h"
#import "SPEGameEngine.h"
#import "SPEGameEndDelegate.h"

@interface SPEGameOverViewController : UIViewController

@property (nonatomic) SPEGameEngine *game;
@property (nonatomic, weak) id<SPEGameEndDelegate> delegate;

//localization
#define R_SHOW_POINTS NSLocalizedStringFromTable(@"R_SHOW_POINTS", @"SPEGameOverViewController", @"Show points")
#define R_SHOW_MONEY NSLocalizedStringFromTable(@"R_SHOW_MONEY", @"SPEGameOverViewController", @"Show money")
#define R_SHOW_BEST_SCORE NSLocalizedStringFromTable(@"R_SHOW_BEST_SCORE", @"SPEGameOverViewController", @"BEST SCORE")
#define R_SHOW_LAST_SCORE NSLocalizedStringFromTable(@"R_SHOW_LAST_SCORE", @"SPEGameOverViewController", @"LAST GAME RESULT")
#define R_FINAL_SCORE NSLocalizedStringFromTable(@"R_FINAL_SCORE", @"SPEGameOverViewController", @"R_FINAL_SCORE ")
#define R_BEST_SCORE NSLocalizedStringFromTable(@"R_BEST_SCORE", @"SPEGameOverViewController", @"R_BEST_SCORE ")



@end

