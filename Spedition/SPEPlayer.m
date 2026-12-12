//
//  SPEPlayer.m
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEPlayer.h"

#define C_PLAYER_NAME           @"SPEPlayer_name"
#define C_PLAYER_COLOR          @"SPEPlayer_color"
#define C_PLAYER_IS_AI          @"SPEPlayer_isAI"
#define C_PLAYER_POSITION       @"SPEPlayer_position"
#define C_PLAYER_MONEY          @"SPEPlayer_money"
#define C_PLAYER_TRUCK_TYPE     @"SPEPlayer_truckType"
#define C_PLAYER_CONTRACTS      @"SPEPlayer_contracts"
#define C_PLAYER_LOADED_CARGO   @"SPEPlayer_loadedCargo"
#define C_PLAYER_SCORE          @"SPEPlayer_score"

@implementation SPEPlayer

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeObject:self.name forKey:C_PLAYER_NAME];
    [aCoder encodeObject:self.color forKey:C_PLAYER_COLOR];
    [aCoder encodeBool:self.isAI forKey:C_PLAYER_IS_AI];
    [aCoder encodeObject:self.position forKey:C_PLAYER_POSITION];
    [aCoder encodeInteger:self.money forKey:C_PLAYER_MONEY];
    [aCoder encodeInteger:self.truckType forKey:C_PLAYER_TRUCK_TYPE];
    [aCoder encodeObject:self.contracts forKey:C_PLAYER_CONTRACTS];
    [aCoder encodeInteger:self.loadedCargo forKey:C_PLAYER_LOADED_CARGO];
    [aCoder encodeInteger:self.score forKey:C_PLAYER_SCORE];
}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if(self)
    {
        self.name = [aDecoder decodeObjectForKey:C_PLAYER_NAME];
        self.color = [aDecoder decodeObjectForKey:C_PLAYER_COLOR];
        self.isAI = [aDecoder decodeBoolForKey:C_PLAYER_IS_AI];
        self.position = [aDecoder decodeObjectForKey:C_PLAYER_POSITION];
        self.money = [aDecoder decodeIntegerForKey:C_PLAYER_MONEY];
        self.truckType = [aDecoder decodeIntegerForKey:C_PLAYER_TRUCK_TYPE];
        self.contracts = [aDecoder decodeObjectForKey:C_PLAYER_CONTRACTS];
        self.loadedCargo = [aDecoder decodeIntegerForKey:C_PLAYER_LOADED_CARGO];
        self.score = [aDecoder decodeIntegerForKey:C_PLAYER_SCORE];
    }

    return self;
}

- (instancetype)initWithName:(NSString *)name isAI:(BOOL)isAI withColor:(UIColor *)color
{
    self.name = name;
    self.color = color;
    self.isAI = isAI;

    self.truckType = van;
    self.contracts = [[NSMutableArray alloc] init];

    return self;
}

- (NSMutableArray *)contracts
{
    if(!_contracts) _contracts = [[NSMutableArray alloc] init];
    return _contracts;
}

- (NSUInteger) capacity
{
    if(_truckType == trailer)
        return GE_TRAILER_UNITS;
    else if(_truckType == truck)
        return GE_TRUCK_UNITS;
    else
        return GE_VAN_UNITS;

}



@end
