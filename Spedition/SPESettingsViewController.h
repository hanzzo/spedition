//
//  SPESettingsViewController.h
//  Spedition
//
//  Created by Hanzzo on 22.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEGameEngine.h"
#import "SPEBoardViewController.h"
#import "SPEGameEndDelegate.h"

@interface SPESettingsViewController : UIViewController
@property (nonatomic, weak) id<SPEGameEndDelegate> delegate;
@property (nonatomic) SPEGameEngine* game;

@end


