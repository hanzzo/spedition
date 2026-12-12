//
//  SPEContractBoardView.h
//  Spedition
//
//  Created by Hanzzo on 26.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPETools.h"
#import "SPEBoardView.h"
#import "SPEHideBoard.h"
#import "SPESwapBoard.h"


@interface SPEContractBoardView : SPEBoardView

@property (nonatomic) UIView *border;
@property (nonatomic) UILabel *captionLabel;
@property (nonatomic) SPEHideBoard *hideBoard;
@property (nonatomic) SPESwapBoard *swapBoard;
@property (nonatomic) UIView* edgeView;

@property (nonatomic) UIScrollView  *contentScrollView;  //for iphone
@property (nonatomic) UIView        *contentView;        //for ipad
@end
