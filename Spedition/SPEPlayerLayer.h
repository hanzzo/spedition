//
//  SPEPlayerLayer.h
//  Spedition
//
//  Created by Hanzzo on 24.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <QuartzCore/QuartzCore.h>
#import "SPEPlayer.h"

@interface SPEPlayerLayer : CALayer
@property (nonatomic) SPEPlayer *player;

- (instancetype)initWithPlayer:(SPEPlayer *)player;

- (void)updateTruckImage;

@end
