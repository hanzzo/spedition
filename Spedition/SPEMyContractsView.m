//
//  SPEMyContractsView.m
//  Spedition
//
//  Created by Hanzzo on 26.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEMyContractsView.h"

@implementation SPEMyContractsView

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self)
    {
        self.captionLabel.text = R_MY_CONTRACTS;

    }
    return self;
}

@end
