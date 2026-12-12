//
//  SPELogView.h
//  Spedition
//
//  Created by Hanzzo on 2.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEBoardView.h"

@interface SPELogView :SPEBoardView

//visuals
@property (nonatomic) UIButton* expandCollapseButton;
@property (nonatomic) UIView* labelContainer;
@property (nonatomic) UILabel* messageLabel;


//data
//@property (nonatomic) NSString* lastMessage;
@property (nonatomic) NSMutableArray* logQueue;
//@property (nonatomic) NSMutableArray* logHistory;
@property (nonatomic) BOOL isAnimating;

//methods
- (void)showMessage:(NSString*)message;
- (void)showMe;
- (void)showMeAfterDelay:(CGFloat)delay;
- (void)hideMe;
- (void)hideMeAfterDelay:(CGFloat)delay;

@end
