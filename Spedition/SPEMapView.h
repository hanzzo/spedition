//
//  SPEMapView.h
//  Spedition
//
//  Created by Hanzzo on 21.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEPlayer.h"
#import "SPEPlayerLayer.h"
#import "SPEBaloonView.h"

@interface SPEMapView : UIView

@property NSDictionary *nodes;

@property (nonatomic) CAShapeLayer *layerRoad;
@property (nonatomic) CAShapeLayer *layerRoadInner;
@property (nonatomic) CAShapeLayer *layerClosedRoadForeground;
@property (nonatomic) CAShapeLayer *layerClosedRoadBackground;

@property (nonatomic) SPEPlayerLayer *layerPlayer1;
@property (nonatomic) SPEPlayerLayer *layerPlayer2;
@property (nonatomic) SPEPlayerLayer *layerPlayer3;
@property (nonatomic) SPEPlayerLayer *layerPlayer4;

@property (nonatomic) UIImageView *diceView;
@property (nonatomic) UIImageView *diceView2;
@property (nonatomic) UILabel* roadClosedInfo;

@property (nonatomic) SPEBaloonView* loadUnloadBaloon;
@property (nonatomic) SPEBaloonView* cityNameBaloon;
@property (nonatomic) UILabel* roadClosedSign;

@property (nonatomic) UILabel* flagStartSign;
@property (nonatomic) UILabel* flagEndSign;

- (id)initWithFrame:(CGRect)frame withMapType:(MapType)mapType;

- (void)drawLinesLayer;
- (void)drawRouteLayerForPath:(NSMutableArray *)path;
- (void)drawRouteLayerForPath:(NSMutableArray *)path withColor:(UIColor *)color;
- (void)drawRouteLayerForPath:(NSMutableArray *)path withColor:(UIColor *)color forActualPath:(NSMutableArray *)actualPath;
- (void)drawDiceAtNode:(SPENode*)node withNumber:(int)number;
- (void)drawDoubleDiceAtNode:(SPENode*)node withNumber1:(int)number withNumber2:(int)number2;

- (void)drawLUBaloonAtNode:(SPENode*)node withText:(NSString*)text;
- (void)drawCityBaloonAtNode:(SPENode*)node scrollViewContentOffset:(CGPoint)offset;
- (void)drawCityBaloonAtNode:(SPENode*)node scrollViewContentOffset:(CGPoint)offset prefix:(NSString*)prefix;
- (void)drawRoadClosedSignAtNode:(SPENode*)node;
- (void)animateRoadClosedSign;

- (void)addPlayerLayerForPlayerIndex:(int)idx forPlayer:(SPEPlayer *)player;
- (void)movePlayerAlongPath:(NSMutableArray *)path forPlayerIndex:(int)idx;

- (void)removeRouteLayer;
- (void)removeActualRouteLayer;
- (void)removeLUBaloon;
- (void)removeCityBaloon;
- (void)removeRoadClosedSign;


@end
