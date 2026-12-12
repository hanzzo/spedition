//
//  SPEStartupSettingsViewController.h
//  Spedition
//
//  Created by Hanzzo on 22.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEGameSettings.h"
#import "SPETools.h"

@protocol StarupSettingsDelegate <NSObject>

@optional
- (void)didSetupGame:(SPEGameSettings*)settings;
@end

@interface SPEStartupSettingsViewController : UIViewController

@property (nonatomic) SPEGameSettings* settings;
@property (nonatomic, weak) id<StarupSettingsDelegate> delegate;


@end

