//
//  SPEGameSettings.m
//  Spedition
//
//  Created by Hanzzo on 22.4.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEGameSettings.h"

#define C_SETTINGS_CARD_LIMIT   @"C_SETTINGS_CARD_LIMIT"
#define C_SETTINGS_USE_AUCTION  @"C_SETTINGS_USE_AUCTION"
#define C_SETTINGS_MAP_TYPE     @"C_SETTINGS_MAP_TYPE"
#define C_SETTINGS_EXPIRE       @"C_SETTINGS_EXPIRE"


@implementation SPEGameSettings

-(void)encodeWithCoder:(NSCoder *)aCoder
{
    [aCoder encodeInteger:self.cardLimit forKey:C_SETTINGS_CARD_LIMIT];
    [aCoder encodeBool:self.useAuction forKey:C_SETTINGS_USE_AUCTION];
    [aCoder encodeInteger:self.mapType forKey:C_SETTINGS_MAP_TYPE];
    [aCoder encodeInteger:self.expireContracts forKey:C_SETTINGS_EXPIRE];
}

-(id)initWithCoder:(NSCoder *)aDecoder
{
    self = [super init];
    if(self)
    {
        _useAuction = [aDecoder decodeBoolForKey:C_SETTINGS_USE_AUCTION];
        _cardLimit = [aDecoder decodeIntForKey:C_SETTINGS_CARD_LIMIT];
        _mapType =[aDecoder decodeIntegerForKey:C_SETTINGS_MAP_TYPE];
        _expireContracts = [aDecoder decodeIntegerForKey:C_SETTINGS_EXPIRE];
    }
    return self;
}

-(id)init
{
    self = [super init];
    if(self)
    {
        _cardLimit = SPE_DEFAULT_CARD_LIMIT;
        _useAuction = SPE_DEFAULT_USE_AUCTION;
        _mapType = SPE_DEFAULT_MAP_TYPE;
        _expireContracts = SPE_DEFAULT_EXPIRE;
    }
    return self;
}

-(id)initWithCardLimit:(NSUInteger)cardLimit
        withUseAuction:(BOOL)useAuction
           withMapType:(MapType)mapType
   withExpireContracts:(NSUInteger)expireContracts
{
    self = [super init];
    if(self)
    {
        _cardLimit = cardLimit;
        _useAuction = useAuction;
        _mapType = mapType;
        _expireContracts = expireContracts;
    }
    return self;
}

@end
