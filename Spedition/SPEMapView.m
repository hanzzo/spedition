//
//  SPEMapView.m
//  Spedition
//
//  Created by Hanzzo on 21.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import "SPEMapView.h"
#import "SPENodeView.h"
#import "SPEPlayerView.h"

@interface SPEMapView()

@property (nonatomic) CAShapeLayer *layerRouteBackground;
@property (nonatomic) CAShapeLayer *layerRouteForeground;
@property (nonatomic) CAShapeLayer *layerRouteBackgroundActual;
@property (nonatomic) CAShapeLayer *layerRouteForegroundActual;





@end

@implementation SPEMapView


- (UIImageView *)diceView
{
    if(!_diceView)
    {
        _diceView = [[UIImageView alloc] initWithFrame:CGRectMake(0,0,UI_ACTION_DICE_SIZE,UI_ACTION_DICE_SIZE)];
        _diceView.image = nil; // [UIImage imageNamed:@"die6"];
    }
    return _diceView;
}
- (UIImageView *)diceView2
{
    if(!_diceView2)
    {
        _diceView2 = [[UIImageView alloc] initWithFrame:CGRectMake(0,0,UI_ACTION_DICE_SIZE,UI_ACTION_DICE_SIZE)];
        _diceView2.image = nil; // [UIImage imageNamed:@"die6"];
    }
    return _diceView2;
}

- (UILabel*)roadClosedInfo
{
    if(!_roadClosedInfo)
    {
        _roadClosedInfo = [[UILabel alloc] initWithFrame:CGRectZero];
        _roadClosedInfo.text = @"Road closed!";
        _roadClosedInfo.textAlignment = NSTextAlignmentCenter;
        _roadClosedInfo.font = UI_BALOON_MESSAGE_FONT;
        _roadClosedInfo.backgroundColor = UI_COLOR_BG;
        _roadClosedInfo.textColor = UI_COLOR_FG;
        _roadClosedInfo.layer.borderColor = UI_COLOR_FG.CGColor;
        _roadClosedInfo.layer.borderWidth = 5.0;

    }
    return _roadClosedInfo;
}

- (UILabel*)roadClosedSign
{
    if(!_roadClosedSign)
    {
        _roadClosedSign = [[UILabel alloc] initWithFrame:CGRectZero];
        _roadClosedSign.font = [UIFont systemFontOfSize:UI_ROAD_CLOSED_SIGN_SIZE];
        _roadClosedSign.text = UI_ROAD_CLOSED_SIGN;
    }
    return _roadClosedSign;
}

-(UILabel *)flagEndSign
{
    if(!_flagEndSign)
    {
        _flagEndSign = [[UILabel alloc] initWithFrame:CGRectZero];
        _flagEndSign.font = [UIFont systemFontOfSize:MAP_FLAG_END_SIGN_SIZE];
        _flagEndSign.text = MAP_END_FLAG;
    }
    return _flagEndSign;
}

-(UILabel *)flagStartSign
{
    if(!_flagStartSign)
    {
        _flagStartSign = [[UILabel alloc] initWithFrame:CGRectZero];
        _flagStartSign.font = [UIFont systemFontOfSize:MAP_FLAG_START_SIGN_SIZE];
        _flagStartSign.text = MAP_START_FLAG;
        //_flagStartSign.shadowColor = [UIColor whiteColor];
        //_flagStartSign.shadowOffset = CGSizeMake(5, 5);
    }
    return _flagStartSign;
}

- (SPEBaloonView*)loadUnloadBaloon
{
    if(!_loadUnloadBaloon) _loadUnloadBaloon = [[SPEBaloonView alloc] initWithFrame:CGRectZero];
    return _loadUnloadBaloon;
}

-(SPEBaloonView *)cityNameBaloon
{
    if(!_cityNameBaloon) _cityNameBaloon = [[SPEBaloonView alloc] initWithFrame:CGRectZero];
    return _cityNameBaloon;
}

- (CAShapeLayer *)layerRoad
{
    if(!_layerRoad) _layerRoad = [CAShapeLayer layer];
    return _layerRoad;
}
- (CAShapeLayer *)layerRoadInner
{
    if(!_layerRoadInner) _layerRoadInner = [CAShapeLayer layer];
    return _layerRoadInner;
}
- (CAShapeLayer *)layerClosedRoadForeground
{
    if(!_layerClosedRoadForeground) _layerClosedRoadForeground = [CAShapeLayer layer];
    return _layerClosedRoadForeground;
}
- (CAShapeLayer *)layerClosedRoadBackground
{
    if(!_layerClosedRoadBackground) _layerClosedRoadBackground = [CAShapeLayer layer];
    return _layerClosedRoadBackground;
}
- (CAShapeLayer *)layerRouteBackground
{
    if (!_layerRouteBackground) _layerRouteBackground = [CAShapeLayer layer];
    return _layerRouteBackground;}

- (CAShapeLayer *)layerRouteForeground
{
    if (!_layerRouteForeground) _layerRouteForeground = [CAShapeLayer layer];
    return _layerRouteForeground;
}
- (CAShapeLayer *)layerRouteBackgroundActual
{
    if (!_layerRouteBackgroundActual) _layerRouteBackgroundActual = [CAShapeLayer layer];
    return _layerRouteBackgroundActual;
}
- (CAShapeLayer *)layerRouteForegroundActual
{
    if (!_layerRouteForegroundActual) _layerRouteForegroundActual = [CAShapeLayer layer];
    return _layerRouteForegroundActual;
}


- (id)initWithFrame:(CGRect)frame withMapType:(MapType)mapType
{
    self = [super initWithFrame:frame];
    if (self)
    {
        // Initialization code

        //map image background
        UIImage *mapImage;
        if(mapType == europe)
        {
            mapImage = [UIImage imageNamed:MAP_EUROPE_FILENAME];
        }
        else if(mapType == unitedstates)
        {
            mapImage = [UIImage imageNamed:MAP_USAEAST_FILENAME];
        }
        else if(mapType == japan)
        {
            mapImage = [UIImage imageNamed:MAP_JAPAN_FILENAME];
        }
        else
        {
            [NSException raise:@"unknown map type!" format:@"unknown map type"];
        }

        UIImageView *mapImageView = [[UIImageView alloc] initWithFrame:frame];
        mapImageView.image = mapImage;
        [self addSubview:mapImageView];
    }
    return self;
}

- (void)drawLinesLayer
{
    if(![[self.layer sublayers] containsObject:self.layerRoad])
    {
        UIBezierPath *path = [[UIBezierPath alloc] init];
        for(SPENode *from in [self.nodes allValues])
        {
            for(SPENode *to in [self.nodes allValues])
            {
                if([from.adjNodes containsObject:to])
                {
                    CGPoint startPoint = CGPointMake(from.xCoord, from.yCoord);
                    CGPoint endPoint =   CGPointMake(to.xCoord, to.yCoord);

                    [path moveToPoint:startPoint];
                    [path addLineToPoint:endPoint];
                }
            }
        }


        self.layerRoad.strokeColor = MAP_ROAD_COLOR;
        self.layerRoad.lineWidth = MAP_ROAD_WIDTH;
        self.layerRoad.path = path.CGPath;
        [self.layer addSublayer:self.layerRoad];

        self.layerRoadInner.strokeColor = [UIColor blackColor].CGColor;
        self.layerRoadInner.lineWidth = MAP_ROAD_WIDTH/4;
        self.layerRoadInner.path = path.CGPath;
        [self.layer insertSublayer:self.layerRoadInner above:self.layerRoad];
    }

    //--------closed road:-------
    UIBezierPath *pathClosed = [[UIBezierPath alloc] init];
    for(SPENode *from in [self.nodes allValues])
    {
        for(SPENode *to in [self.nodes allValues])
        {
            if([from.adjNodes containsObject:to] && ![to.adjNodes containsObject:from])
            {
                CGPoint startPoint = CGPointMake(from.xCoord, from.yCoord);
                CGPoint endPoint =   CGPointMake(to.xCoord, to.yCoord);

                [pathClosed moveToPoint:startPoint];

                [pathClosed addLineToPoint:endPoint];
            }
        }
    }
    if([[self.layer sublayers] containsObject:self.layerClosedRoadBackground]) [self.layerClosedRoadBackground removeFromSuperlayer];
    self.layerClosedRoadBackground.strokeColor = [UIColor yellowColor].CGColor;
    self.layerClosedRoadBackground.lineWidth = MAP_ROAD_WIDTH;
    self.layerClosedRoadBackground.path = pathClosed.CGPath;
    [self.layer insertSublayer:self.layerClosedRoadBackground above:self.layerRoadInner];

    if([[self.layer sublayers] containsObject:self.layerClosedRoadForeground]) [self.layerClosedRoadForeground removeFromSuperlayer];
    self.layerClosedRoadForeground.strokeColor = [UIColor blackColor].CGColor;
    self.layerClosedRoadForeground.lineWidth = MAP_ROAD_WIDTH;
    self.layerClosedRoadForeground.lineDashPattern = MAP_ROUTE_DASH_PATTERN;
    self.layerClosedRoadForeground.path = pathClosed.CGPath;
    [self.layer insertSublayer:self.layerClosedRoadForeground above:self.layerClosedRoadBackground];
    //---------------------


}

- (void)drawRouteLayerForPath:(NSMutableArray *)path
{
    [self drawRouteLayerForPath:path withColor:nil forActualPath:nil];
}

- (void)drawRouteLayerForPath:(NSMutableArray *)path withColor:(UIColor *)color
{
    [self drawRouteLayerForPath:path withColor:color forActualPath:nil];
}

- (void)drawRouteLayerForPath:(NSMutableArray *)path withColor:(UIColor *)color forActualPath:(NSMutableArray *)actualPath
{
    [self removeRouteLayer];

    UIBezierPath *bpath = [SPETools getBezierPathForNodePath:path];

    UIColor *foregroundRouteColor = [UIColor whiteColor];
    if(color)
    {
        foregroundRouteColor = color;
    }
    else //generic route, add flags
    {
        [self drawEndFlagAtNode:(SPENode *)[path objectAtIndex:0]];
        [self drawStartFlagAtNode:(SPENode *)[path objectAtIndex:[path count]-1]];
        
//        self.finishFlagLayer = [[CALayer alloc] init];
//        self.finishFlagLayer.bounds = CGRectMake(0, 0, MAP_FLAG_SIZE, MAP_FLAG_SIZE);
//        self.finishFlagLayer.anchorPoint = CGPointMake(1, 1);
//        self.finishFlagLayer.contents = (id)[UIImage imageNamed:@"checkered_flag"].CGImage;
//        self.finishFlagLayer.position = CGPointMake(
//                                                    ((SPENode *)[path objectAtIndex:0]).xCoord,
//                                                    ((SPENode *)[path objectAtIndex:0]).yCoord
//                                                    );
//        [self.layer addSublayer:self.finishFlagLayer];
//
//        self.startFlagLayer = [[CALayer alloc] init];
//        self.startFlagLayer.bounds = CGRectMake(0, 0, MAP_FLAG_SIZE, MAP_FLAG_SIZE);
//        self.startFlagLayer.anchorPoint = CGPointMake(1, 1);
//        self.startFlagLayer.contents = (id)[UIImage imageNamed:@"green_flag2"].CGImage;
//        self.startFlagLayer.position = CGPointMake(
//                                                   ((SPENode *)[path objectAtIndex:[path count]-1]).xCoord,
//                                                   ((SPENode *)[path objectAtIndex:[path count]-1]).yCoord
//                                                   );
//        [self.layer addSublayer:self.startFlagLayer];


    }

    UIColor *backgroundRouteColor = MAP_ROUTE_BG_COLOR;
    if(actualPath)
    {
        backgroundRouteColor = MAP_ROUTE_ACT_BG_COLOR;
    }

    self.layerRouteBackground.lineCap = kCALineCapRound;
    self.layerRouteBackground.strokeColor = backgroundRouteColor.CGColor;
    self.layerRouteBackground.lineWidth = MAP_ROUTE_BG_WIDTH;
    self.layerRouteBackground.path = bpath.CGPath;
    [self.layer insertSublayer:self.layerRouteBackground below:self.layerPlayer1];

    self.layerRouteForeground.lineCap = kCALineCapButt;
    self.layerRouteForeground.lineDashPattern = MAP_ROUTE_DASH_PATTERN;
    self.layerRouteForeground.strokeColor = foregroundRouteColor.CGColor;
    self.layerRouteForeground.lineWidth = MAP_ROUTE_FG_WIDTH;
    self.layerRouteForeground.path = bpath.CGPath;
    [self.layer insertSublayer:self.layerRouteForeground below:self.layerPlayer1];

    if(actualPath)
    {
        UIBezierPath *bpathActual = [SPETools getBezierPathForNodePath:actualPath];

        self.layerRouteBackgroundActual.lineCap = kCALineCapRound;
        self.layerRouteBackgroundActual.strokeColor = MAP_ROUTE_BG_COLOR.CGColor;
        self.layerRouteBackgroundActual.lineWidth = MAP_ROUTE_BG_WIDTH;
        self.layerRouteBackgroundActual.path = bpathActual.CGPath;
        [self.layer insertSublayer:self.layerRouteBackgroundActual below:self.layerPlayer1];

        self.layerRouteForegroundActual.lineCap = kCALineCapButt;
        self.layerRouteForegroundActual.lineDashPattern = MAP_ROUTE_DASH_PATTERN;
        self.layerRouteForegroundActual.strokeColor = foregroundRouteColor.CGColor;
        self.layerRouteForegroundActual.lineWidth = MAP_ROUTE_FG_WIDTH;
        self.layerRouteForegroundActual.path = bpathActual.CGPath;
        [self.layer insertSublayer:self.layerRouteForegroundActual below:self.layerPlayer1];


    }
}

-(void)drawDiceAtNode:(SPENode *)node withNumber:(int)number
{
    //also draw dice at the end of actual route
    self.diceView.image = [UIImage imageNamed:[NSString stringWithFormat:@"die%d", number]];
    [self.diceView setFrame:CGRectMake(
                                       node.xCoord +50,
                                       node.yCoord -50,
                                       UI_ACTION_DICE_SIZE,
                                       UI_ACTION_DICE_SIZE)
     ];
    
    [self addSubview:self.diceView];
}
-(void)drawDoubleDiceAtNode:(SPENode *)node withNumber1:(int)number1 withNumber2:(int)number2
{
    //also draw dice at the end of actual route
    self.diceView.image = [UIImage imageNamed:[NSString stringWithFormat:@"die%d", number1]];
    [self.diceView setFrame:CGRectMake(
                                       node.xCoord +50,
                                       node.yCoord -50,
                                       UI_ACTION_DICE_SIZE,
                                       UI_ACTION_DICE_SIZE)
     ];
    [self addSubview:self.diceView];

    self.diceView2.image = [UIImage imageNamed:[NSString stringWithFormat:@"die%d", number2]];
    [self.diceView2 setFrame:CGRectMake(
                                       node.xCoord +50 + UI_ACTION_DICE_SIZE,
                                       node.yCoord -50,
                                       UI_ACTION_DICE_SIZE,
                                       UI_ACTION_DICE_SIZE)
     ];
    [self addSubview:self.diceView2];


}

- (void)drawLUBaloonAtNode:(SPENode*)node withText:(NSString *)text
{
    [self removeLUBaloon];

    [self.loadUnloadBaloon setFrame:CGRectMake(
                                               node.xCoord - UI_BALOON_MESSAGE_WIDTH,
                                               node.yCoord - UI_BALOON_MESSAGE_HEIGHT/2,
                                               UI_BALOON_MESSAGE_WIDTH,
                                               UI_BALOON_MESSAGE_HEIGHT)
     ];

    self.loadUnloadBaloon.textLabel.text = text;
    [self addSubview:self.loadUnloadBaloon];
}
- (void)drawCityBaloonAtNode:(SPENode*)node scrollViewContentOffset:(CGPoint)offset
{
    [self drawCityBaloonAtNode:node scrollViewContentOffset:offset prefix:@"⦿ "];
}
- (void)drawCityBaloonAtNode:(SPENode*)node scrollViewContentOffset:(CGPoint)offset prefix:(NSString *)prefix
{
    if(!node.isCity) return;

    if([[NSString stringWithFormat:@"%@%@", prefix, node.name] isEqualToString: self.cityNameBaloon.textLabel.text] && [self.cityNameBaloon superview])
    {
        [self removeCityBaloon];
        return;
    }

    [self removeCityBaloon];

    CGFloat leftEdge = node.xCoord - offset.x - UI_BALOON_CITY_MESSAGE_WIDTH - 100.0;
    BOOL right = leftEdge < 0.0;
    CGFloat xShift = right? 50.0 : -UI_BALOON_CITY_MESSAGE_WIDTH;

    self.cityNameBaloon.isRight = right;
    [self.cityNameBaloon setFrame:CGRectMake(
                                               node.xCoord + xShift,
                                               node.yCoord - UI_BALOON_CITY_MESSAGE_HEIGHT/2,
                                               UI_BALOON_CITY_MESSAGE_WIDTH,
                                               UI_BALOON_CITY_MESSAGE_HEIGHT)
     ];

    self.cityNameBaloon.textLabel.text = [NSString stringWithFormat:@"%@%@", prefix, node.name];
    [self addSubview:self.cityNameBaloon];
    [self.cityNameBaloon setNeedsDisplay];
//    [UIView transitionWithView:self.cityNameBaloon
//                      duration:0.4
//                       options:UIViewAnimationOptionTransitionCrossDissolve
//                    animations:NULL
//                    completion:NULL];
//
//    self.cityNameBaloon.hidden = NO;
}

-(void)drawStartFlagAtNode:(SPENode *)node
{
    //red flag pos
//    [self.flagStartSign setFrame:CGRectMake(
//                                             node.xCoord-UI_FLAG_FRAME_SIZE/2+13,
//                                             node.yCoord-UI_FLAG_FRAME_SIZE/2-55,
//                                             UI_FLAG_FRAME_SIZE ,
//                                             UI_FLAG_FRAME_SIZE )
    //house pos
    [self.flagStartSign setFrame:CGRectMake(
                                             node.xCoord-UI_FLAG_FRAME_SIZE/2-10,
                                             node.yCoord-UI_FLAG_FRAME_SIZE/2-20,
                                             UI_FLAG_FRAME_SIZE ,
                                             UI_FLAG_FRAME_SIZE )


     ];
    [self addSubview:self.flagStartSign];
}
-(void)drawEndFlagAtNode:(SPENode *)node
{
    [self.flagEndSign setFrame:CGRectMake(
                                             node.xCoord-UI_FLAG_FRAME_SIZE/2+47,
                                             node.yCoord-UI_FLAG_FRAME_SIZE/2-43,
                                             UI_FLAG_FRAME_SIZE ,
                                             UI_FLAG_FRAME_SIZE )
     ];
    [self addSubview:self.flagEndSign];
}

-(void)drawRoadClosedSignAtNode:(SPENode *)node
{


    [self.roadClosedSign setFrame:CGRectMake(
                                               node.xCoord-UI_ROAD_CLOSED_FRAME_SIZE/2,
                                               node.yCoord-UI_ROAD_CLOSED_FRAME_SIZE/2,
                                               UI_ROAD_CLOSED_FRAME_SIZE ,
                                               UI_ROAD_CLOSED_FRAME_SIZE )
     ];


    [self addSubview:self.roadClosedSign];


}


-(void)animateRoadClosedSign
{
    [UIView animateWithDuration:UI_ROAD_CLOSED_ANIM_DURATION /2
                     animations:^{
                         self.roadClosedSign.transform = CGAffineTransformMakeScale(5,5);
                     }
                     completion:^(BOOL fin){
                         [UIView animateWithDuration:UI_ROAD_CLOSED_ANIM_DURATION /2
                                          animations:^{
                                              self.roadClosedSign.transform = CGAffineTransformMakeScale(1,1);
                                          }
                                          completion:nil];
                     }];
}

-(void)removeRoadClosedSign
{
    if([self.roadClosedSign superview])
       [self.roadClosedSign removeFromSuperview];
}

- (void)removeRouteLayer
{
    [self.layerRouteBackground removeFromSuperlayer];
    [self.layerRouteForeground removeFromSuperlayer];

    [self.flagEndSign removeFromSuperview];
    [self.flagStartSign removeFromSuperview];
}
- (void)removeActualRouteLayer
{
    [self.layerRouteBackgroundActual removeFromSuperlayer];
    [self.layerRouteForegroundActual removeFromSuperlayer];
    [self.diceView removeFromSuperview];
    [self.diceView2 removeFromSuperview];
    [self.roadClosedInfo removeFromSuperview];
}

- (void)removeLUBaloon
{
    if([self.loadUnloadBaloon superview])
        [self.loadUnloadBaloon removeFromSuperview];
}

- (void)removeCityBaloon
{
    if([self.cityNameBaloon superview])
    {
//
//        [UIView transitionWithView:self.cityNameBaloon
//                          duration:0.4
//                           options:UIViewAnimationOptionTransitionCrossDissolve
//                        animations:NULL
//                        completion:NULL];
//
//        self.cityNameBaloon.hidden = YES;
        [self.cityNameBaloon removeFromSuperview];
    }
}

- (void)addPlayerLayerForPlayerIndex:(int)idx forPlayer:(SPEPlayer *)player
{
    switch(idx)
    {
        case 0:
            self.layerPlayer1 = [[SPEPlayerLayer alloc]initWithPlayer:player];
            [self.layer addSublayer:self.layerPlayer1];
            break;
        case 1:
            self.layerPlayer2 = [[SPEPlayerLayer alloc]initWithPlayer:player];
            [self.layer addSublayer:self.layerPlayer2];
            break;
        case 2:
            self.layerPlayer3 = [[SPEPlayerLayer alloc]initWithPlayer:player];
            [self.layer addSublayer:self.layerPlayer3];
            break;
        case 3:
            self.layerPlayer4 = [[SPEPlayerLayer alloc]initWithPlayer:player];
            [self.layer addSublayer:self.layerPlayer4];
            break;
        default:
            [NSException raise:@"invalid player index!" format:@"player index must be between 0-3"];
    }
}

- (SPEPlayerLayer *)getPlayerLayerForPlayerIndex:(int)idx
{
    switch(idx)
    {
        case 0:
            return self.layerPlayer1;
        case 1:
            return self.layerPlayer2;
        case 2:
            return self.layerPlayer3;
        case 3:
            return self.layerPlayer4;
        default:
            return nil;
    }
}

- (void)movePlayerAlongPath:(NSMutableArray *)path forPlayerIndex:(int)idx
{
    CGFloat x = ((SPENode *)[path objectAtIndex:0]).xCoord;
    CGFloat y = ((SPENode *)[path objectAtIndex:0]).yCoord;
    [self getPlayerLayerForPlayerIndex:idx].position = CGPointMake(x,y);

    CAKeyframeAnimation *anim = [CAKeyframeAnimation animationWithKeyPath:@"position"];
    anim.path = [SPETools getBezierPathForNodePathInvertedCurved4:path].CGPath;
    anim.rotationMode = kCAAnimationRotateAutoReverse;
    anim.repeatCount = 0;
    anim.duration = UI_TRUCK_DURATION_MOVE * [path count];
    anim.fillMode = kCAFillModeForwards;
    anim.removedOnCompletion = NO;
    anim.delegate = self;
    [[self getPlayerLayerForPlayerIndex:idx] addAnimation:anim forKey:@"moveTruck"];
}

- (void)animationDidStop:(CAAnimation *)anim finished:(BOOL)flag
{
    //[self removeRouteLayer];
    //[self removeActualRouteLayer];

    [[NSNotificationCenter defaultCenter]
     postNotificationName:@"MovementEnded"
     object:self];
}

//-(void)scrollToNode:(SPENode*)node
//{
//    CGFloat zs = ((UIScrollView*)[self superview]).zoomScale;
//    CGFloat newX = node.xCoord*zs  - (((UIScrollView*)[self superview]).frame.size.width/2);
//    CGFloat newY = node.yCoord*zs  - (((UIScrollView*)[self superview]).frame.size.height/2);;
//    if(newX <0) newX=0;
//    if(newX > ((UIScrollView*)[self superview]).contentSize.width - ((UIScrollView*)[self superview]).frame.size.width) newX = ((UIScrollView*)[self superview]).contentSize.width - ((UIScrollView*)[self superview]).frame.size.width;
//    if(newY <0) newY=0;
//    if(newY > ((UIScrollView*)[self superview]).contentSize.height - ((UIScrollView*)[self superview]).frame.size.height) newY = ((UIScrollView*)[self superview]).contentSize.height - ((UIScrollView*)[self superview]).frame.size.height;
//
//    CGPoint nodePt = CGPointMake(newX, newY);
//    //NSLog(@"nodePt=%@",NSStringFromCGPoint(nodePt));
//    [((UIScrollView*)[self superview]) setContentOffset:nodePt animated:YES];
//    
//    
//    
//}

- (void)setTransform:(CGAffineTransform)transform
{
    [super setTransform:transform];

    CGAffineTransform invertedTransform = CGAffineTransformInvert(transform);
    for (UIView *v in [self subviews])
    {
        if([v isKindOfClass:[SPENodeView class]])
        {
            [v setTransform:invertedTransform];
        }
    }



}



@end
