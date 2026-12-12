//
//  SPEBoardView.h
//  Spedition
//
//  Created by Hanzzo on 3.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>

#import "SPETools.h"
#import "SPEConstants.h"

@interface SPEBoardView : UIView

typedef NS_ENUM(NSInteger, SlideDirection)
{
    right,
    left
};

@property (nonatomic) BOOL isVisible;
@property (nonatomic) BOOL isPutAside;

- (void) slideAwayInDirection:(SlideDirection)direction;
- (void) slideInFromDirection:(SlideDirection)direction;
- (void) togglePutAside;



#define R_OFFERINGS NSLocalizedStringFromTable(@"R_OFFERINGS", @"SPEBoardView", @"Offerings -- Offerings board title")
#define R_MY_CONTRACTS NSLocalizedStringFromTable(@"R_MY_CONTRACTS", @"SPEBoardView", @"My Contracts -- My Contracts board title")

@end
