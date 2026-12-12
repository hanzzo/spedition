//
//  SPEPlayerLayer.m
//  Spedition
//
//  Created by Hanzzo on 24.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEPlayerLayer.h"

@implementation SPEPlayerLayer

- (instancetype)initWithPlayer:(SPEPlayer *)player //init with player because of color, position (just for init)
{
    self = [super init];
    if(self)
    {
        self.player = player;
        self.bounds = CGRectMake(0, 0, PLAYER_IMAGE_WIDTH, PLAYER_IMAGE_HEIGHT);
        self.position = CGPointMake(player.position.xCoord, player.position.yCoord);

        [self updateTruckImage];

    }
    return self;
}

-(void)updateTruckImage
{
    NSString* color;
    NSString* type;
    CGFloat scale;

    if(self.player.color == PLAYER_COLOR1) color = @"YELLOW";
    if(self.player.color == PLAYER_COLOR2) color = @"RED";
    if(self.player.color == PLAYER_COLOR3) color = @"GREEN";
    if(self.player.color == PLAYER_COLOR4) color = @"BLUE";
    if(self.player.truckType == van) { type = @"van"; scale = 1.0; }
    if(self.player.truckType == truck) { type = @"truck"; scale = 1.17; }
    if(self.player.truckType == trailer) { type = @"trailer"; scale = 1.14; }

    self.contents = (id)[UIImage imageNamed:[NSString stringWithFormat:@"%@_%@", type, color]].CGImage;
    self.bounds = CGRectMake(self.bounds.origin.x, self.bounds.origin.y, self.bounds.size.width*scale, self.bounds.size.height);

}


@end
