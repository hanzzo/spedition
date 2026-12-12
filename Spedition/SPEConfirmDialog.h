//
//  SPEConfirmDialog.h
//  Spedition
//
//  Created by Hanzzo on 12.3.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>

@interface SPEConfirmDialog : UIView
@property (nonatomic) UILabel* message;
@property (nonatomic) UIButton* yesButton;
@property (nonatomic) UIButton* noButton;

//localization
#define R_YES NSLocalizedStringFromTable(@"R_YES", @"SPEConfirmDialog", @"Yes")
#define R_NO NSLocalizedStringFromTable(@"R_NO", @"SPEConfirmDialog", @"No")
@end
