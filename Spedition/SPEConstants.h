//
//  SPEConstants.h
//  Spedition
//
//  Created by Hanzzo on 16.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <Foundation/Foundation.h>

//#define DEBUGGING
//#define DEBUGGING2

#define UI_VIDEO_NAME               @"truck_bg2"

//map drawing
#define MAP_EUROPE_FILENAME         @"EUR_BIG_D3"
#define MAP_USAEAST_FILENAME        @"usa_east2"
#define MAP_JAPAN_FILENAME          @"japan_3"
#define MAP_WIDTH                   4096
#define MAP_HEIGHT                  3072
#define MAP_NODEVIEW_SIZE           30.0
#define MAP_INITIAL_ZOOMSCALE       0.25
#define MAP_ROAD_WIDTH              3.5
#define MAP_ROAD_COLOR              [UIColor whiteColor].CGColor
#define MAP_ROUTE_BG_WIDTH          45.0
#define MAP_ROUTE_BG_COLOR          [UIColor blackColor]
#define MAP_ROUTE_ACT_BG_COLOR      [UIColor darkGrayColor]
#define MAP_ROUTE_FG_WIDTH          7.5
#define MAP_ROUTE_DASH_PATTERN      @[@20, @10]
#define MAP_FLAG_SIZE               100.0
#define MAP_START_FLAG              @"🏠"
#define MAP_END_FLAG                @"🏁"
#define MAP_FLAG_START_SIGN_SIZE    140.0
#define MAP_FLAG_END_SIGN_SIZE      110.0
#define UI_FLAG_FRAME_SIZE          120.0 

//PLAYER
#define PLAYER_COLOR1               [UIColor yellowColor]
#define PLAYER_COLOR2               [UIColor redColor]
#define PLAYER_COLOR3               [UIColor greenColor]
#define PLAYER_COLOR4               [UIColor blueColor]
#define PLAYER_IMAGE_WIDTH          250.0 /1.2
#define PLAYER_IMAGE_HEIGHT         110.0 /1.2

//contracts , board
#define UI_CONTRACT_CARD_WIDTH          ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 250.0 : 160.0)
#define UI_CONTRACT_CARD_HEIGHT         105.0
#define UI_CONTRACT_CARD_PADDING        15.0
#define UI_CONTRACT_CARD_BUTTON_WIDTH   80.0
#define UI_CONTRACT_CARD_BUTTON_HEIGHT  30.0
#define UI_BOARD_WIDTH                  UI_CONTRACT_CARD_WIDTH + UI_CONTRACT_CARD_PADDING*2
#define UI_BOARD_Y_OFFSET               20.0
#define UI_BOARD_BORDER_WIDTH           2.0
#define UI_BUTTON_RADIUS                8.0
#define UI_BOARD_BG_ALPHA               0.4
#define UI_BOARD_CONTENT_OFFSET         15.0
#define UI_BOARD_SLIDE_AWAY_OFFSET      1500.0
#define UI_BOARD_LABEL_WIDTH            ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 200.0 : 165.0)
#define UI_BOARD_LABEL_HEIGHT           30.0

#define UI_QUIT_BUTTON_ALPHA            ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 0.3 : 0.65)

//fonts
#define UI_ALERT_FONT                   ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? [UIFont fontWithName:@"AmericanTypewriter" size:20.0]:[UIFont fontWithName:@"AmericanTypewriter" size:15.0])
#define UI_BORAD_LABEL_FONT             ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? [UIFont fontWithName:@"AmericanTypewriter" size:20.0]:[UIFont fontWithName:@"AmericanTypewriter" size:18.0])
#define UI_CONTRACT_FONT7               [UIFont fontWithName:@"AmericanTypewriter" size:7]
#define UI_CONTRACT_FONT8               [UIFont fontWithName:@"AmericanTypewriter" size:8]
#define UI_CONTRACT_FONT9               [UIFont fontWithName:@"AmericanTypewriter" size:9]
#define UI_CONTRACT_FONT10              [UIFont fontWithName:@"AmericanTypewriter" size:10]
#define UI_CONTRACT_FONT15              [UIFont fontWithName:@"AmericanTypewriter" size:15.0]
#define UI_CONTRACT_FONT15BOLD          [UIFont fontWithName:@"AmericanTypewriter-Bold" size:15.0]
#define UI_CONTRACT_FONT13              [UIFont fontWithName:@"AmericanTypewriter" size:13.0]
#define UI_CONTRACT_FONT20              [UIFont fontWithName:@"AmericanTypewriter" size:20.0]
#define UI_CONTRACT_FONT18              [UIFont fontWithName:@"AmericanTypewriter" size:18.0]
#define UI_CONTRACT_FONT25              [UIFont fontWithName:@"AmericanTypewriter" size:25]
#define UI_CONTRACT_FONT30              [UIFont fontWithName:@"AmericanTypewriter" size:30]
#define UI_CONTRACT_FONT35              [UIFont fontWithName:@"AmericanTypewriter" size:35]
#define UI_BALOON_MESSAGE_FONT          [UIFont fontWithName:@"AmericanTypewriter" size:50]
#define  UI_ACTION_BUTTON_FONT          [UIFont fontWithName:@"AmericanTypewriter" size:30.0]


//UI animations delays
#ifdef DEBUGGING
    #define UI_CONTRACT_CARD_DURATION_MOVE  0.01
    #define UI_CONTRACT_CARD_DURATION_DELAY 0.01
    #define UI_TRUCK_DURATION_MOVE          0.01
    #define UI_END_AUCTION_DELAY            0.6
    #define UI_BID_AUCTION_DELAY            0.01
    #define UI_PASS_AUCTION_DELAY           0.01
    #define UI_TOAST_DURATION               0.01
    #define UI_TOAST_DELAY                  0.01
    #define UI_AI_DELAY_INCREMENT           0.3
    #define UI_REMOVE_CARD_DURATION         0.01
    #define UI_SLIDE_DURATION               0.01
    #define UI_TRANSITION_DURATION          0.01
    #define UI_FADE_DURATION                0.01
    #define UI_STAMP_LABEL_FADE_DURATION    0.01
    #define UI_LOG_SLIDE_DURATION           0.01
    #define UI_PLAYER_BOARD_SLIDE_DURATION  0.01
    #define UI_ROAD_CLOSED_ANIM_DURATION    0.01
    #define UI_HILITE_REWARD_DURATION       0.3

#endif
#ifndef DEBUGGING
    #define UI_CONTRACT_CARD_DURATION_MOVE  0.2
    #define UI_CONTRACT_CARD_DURATION_DELAY 0.2
    #define UI_TRUCK_DURATION_MOVE          0.4
    #define UI_END_AUCTION_DELAY            1.2
    #define UI_BID_AUCTION_DELAY            1.5
    #define UI_PASS_AUCTION_DELAY           1.5
    #define UI_TOAST_DURATION               0.2
    #define UI_TOAST_DELAY                  1.0
    #define UI_AI_DELAY_INCREMENT           1.0
    #define UI_REMOVE_CARD_DURATION         0.4
    #define UI_BOARD_SLIDE_DURATION         0.6
    #define UI_TRANSITION_DURATION          1.0
    #define UI_FADE_DURATION                0.4
    #define UI_STAMP_LABEL_FADE_DURATION    1.0
    #define UI_LOG_SLIDE_DURATION           1.0
    #define UI_PLAYER_BOARD_SLIDE_DURATION  1.3
    #define UI_ROAD_CLOSED_ANIM_DURATION    1.0
    #define UI_HILITE_REWARD_DURATION       3.5

#endif

#define UI_CONTRACT_TRUCK_WIDTH         50.0 * ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 1.3 : 0.9)
#define UI_CONTRACT_TRUCK_HEIGHT        25.0 * ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 1.3 : 0.9)
#define UI_CONTRACT_TRUCK_LEFT           ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 15.0 : 7.0)


//player board
#define UI_PLAYER_BOARD_FONT            ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? UI_CONTRACT_FONT15 : UI_CONTRACT_FONT13)
#define UI_PLAYER_BOARD_NAME_WIDTH      ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 100.0 : 88.0)
#define UI_PLAYER_BOARD_MONEY_WIDTH     ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 140.0 : 128.0)
#define UI_PLAYER_BOARD_TRUCK_WIDTH     50.0
#define UI_PLAYER_BOARD_CAPA_WIDTH      ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 55.0 : 45.0)
#define UI_PLAYER_BOARD_BUY_WIDTH       30.0
#define UI_PLAYER_BOARD_ACTIVE_ALPHA    0.7
#define UI_PLAYER_BOARD_INACTIVE_ALPHA  0.3
#define UI_PLAYER_BOARD_Y_OFFSET        ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 10.0 : 5.0)
#define UI_PLAYER_BOARD_PADDING         3.0
#define UI_PLAYER_BOARD_CONTENT_HEIGHT  25.0 //30.0
#define UI_PLAYER_BOARD_CONTENT_PAD     3.0
#define UI_PLAYER_BOARD_NAME_X          UI_PLAYER_BOARD_CONTENT_PAD
#define UI_PLAYER_BOARD_MONEY_X         (UI_PLAYER_BOARD_NAME_X + UI_PLAYER_BOARD_NAME_WIDTH + UI_PLAYER_BOARD_CONTENT_PAD)
#define UI_PLAYER_BOARD_TRUCK_X         (UI_PLAYER_BOARD_MONEY_X + UI_PLAYER_BOARD_MONEY_WIDTH + UI_PLAYER_BOARD_CONTENT_PAD)
#define UI_PLAYER_BOARD_CAPA_X          (UI_PLAYER_BOARD_TRUCK_X + UI_PLAYER_BOARD_TRUCK_WIDTH + UI_PLAYER_BOARD_CONTENT_PAD)
#define UI_PLAYER_BOARD_BUY_X           (UI_PLAYER_BOARD_CAPA_X + UI_PLAYER_BOARD_CAPA_WIDTH + UI_PLAYER_BOARD_CONTENT_PAD)
#define UI_PLAYER_BOARD_WIDTH           (UI_PLAYER_BOARD_NAME_WIDTH+UI_PLAYER_BOARD_MONEY_WIDTH+UI_PLAYER_BOARD_TRUCK_WIDTH+UI_PLAYER_BOARD_CAPA_WIDTH+UI_PLAYER_BOARD_BUY_WIDTH+UI_PLAYER_BOARD_CONTENT_PAD*6)
#define UI_PLAYER_BOARD_HEIGHT          (UI_PLAYER_BOARD_CONTENT_HEIGHT + UI_PLAYER_BOARD_CONTENT_PAD*2)

#define UI_BALOON_WIDTH                 270.0
#define UI_BALOON_MESSAGE_WIDTH         600
#define UI_BALOON_MESSAGE_HEIGHT        250
#define UI_BALOON_MESSAGE_ALPHA         0.88
#define UI_BALOON_CITY_MESSAGE_WIDTH         600
#define UI_BALOON_CITY_MESSAGE_HEIGHT        200

#define UI_ROAD_CLOSED_SIGN_SIZE        80.0
#define UI_ROAD_CLOSED_SIGN             @"⚠️"
#define UI_ROAD_CLOSED_FRAME_SIZE       80.0 //#013 fix

#define UI_ACTION_BUTTON_WIDTH          55.0
#define UI_ACTION_BUTTON_HEIGHT         55.0 //45
#define UI_ACTION_BUTTON_TOP_OFFSET     20.0
#define UI_ACTION_BUTTON_SPACING        10.0
#define UI_ACTION_DICE_SIZE             100.0
#define UI_CARGO_WHITE_CHAR             @"○"//@"▫︎" //
#define UI_CARGO_BLACK_CHAR             @"●"//@"▪︎" //

#define UI_BUTTON_PRESSED_COLOR         [UIImage imageNamed:@"white"]
#define UI_BUTTON_PRESSED_COLOR_INV     [UIImage imageNamed:@"black"]

#define UI_COLOR_BG                     [UIColor whiteColor]
#define UI_COLOR_FG                     [UIColor blackColor]
#define UI_COLOR_LIGHTBLUE              [UIColor colorWithRed:90/255.0f green:195/255.0f blue:255/255.0f alpha:1.0f]
#define UI_COLOR_DARKBLUE               [UIColor colorWithRed:30/255.0f green:65/255.0f blue:123/255.0f alpha:1.0f]
#define UI_COLOR_DARKYELLOW             [UIColor colorWithRed:178/255.0f green:165/255.0f blue:23/255.0f alpha:1.0f]
#define UI_COLOR_DARKRED                [UIColor colorWithRed:255/255.0f green:28/255.0f blue:64/255.0f alpha:1.0f]
#define UI_DIM_ALPHA                    0.7

#define UI_LOG_WIDTH                    ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ?  470.0 : 350.0)
#define UI_LOG_HEIGHT                   15.0
#define UI_LOG_ALPHA                    0.8 //((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 0.35 : 0.5)

#define UI_SWAP_BOARD_HEIGHT            35
#define UI_SWAP_BOARD_WIDTH             35
#define UI_HIDE_BOARD_HEIGHT            35
#define UI_HIDE_BOARD_WIDTH             35

//auction
#define UI_AUCTION_PV_PAD               6.0
#define UI_AUCTION_BOARD_Y_OFFSET       20.0
#define UI_AUCTION_BOARD_CONTENT_OFFSET 13.0
#define UI_AUCTION_BUTTON_RADIUS        4.0
//#define UI_AUCTION_BOARD_WIDTH          ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? (UI_PLAYER_BOARD_WIDTH*1.0) : (UI_PLAYER_BOARD_WIDTH))
#define UI_AUCTION_BOARD_WIDTH          UI_PLAYER_BOARD_WIDTH
#define UI_AUCTION_BOARD_HEIGHT         ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? 46.0 : 31.0)
//#define  UI_AUCTION_BUTTON_FONT         ((UI_USER_INTERFACE_IDIOM() == UIUserInterfaceIdiomPad) ? [UIFont fontWithName:@"AmericanTypewriter" size:18.0] : [UIFont fontWithName:@"AmericanTypewriter" size:14.0] )
#define  UI_AUCTION_BUTTON_FONT         [UIFont fontWithName:@"AmericanTypewriter" size:14.0] 
#define UI_AUCTION_PLAYER_VIEW_ALPHA    0.93

//tags
#define TAG_LINES       1001
#define TAG_TESTNODE    1002
#define TAG_MOVEDNODE   9999

//engine
#define GE_DICE                 6 //number of sides per die
#define GE_NUMBER_OF_DICE       1 //1 die or 2 dice per move
#define GE_BONUS_DIE_CHANCE     15
#define GE_OFFERED_CONTRACTS    5 //offered contracts on board
#define GE_MAX_ACQ_CONTRACTS    5
#define GE_MAX_AGE_OF_OFFER     4
#define GE_VAN_PRICE            0
#define GE_TRUCK_PRICE          200 //times card limit
#define GE_TRAILER_PRICE        300 //..
#define GE_VAN_UNITS            10
#define GE_TRUCK_UNITS          20
#define GE_TRAILER_UNITS        30
//#define GE_MAX_UNITS            30.0 //used for price calculation
#define GE_MAX_CONTRACT_UNITS   30
#define GE_REWARD_MULTIPLIER    1000.0
#define GE_IMMEDIATELY_LOADABLE 1
#define GE_LOADABLE_LATER       2
#define GE_NOT_LOADABLE         0
#define GE_AI_UPGRADE_THRESHHOLD 4 //minimum of cards (times player count) left in deck to allow AI upgrade
#define GE_MAX_BONUS_PERCENT    20.0
#define GE_CLOSED_ROAD_CHANCE   16
//#define GE_CONTRACT_ROUNDS      4.0

//city IDs for direct use
#define IDPRAHA         @"PRG"
#define IDBRATISLAVA    @"BTS"
#define IDBERLIN        @"BER"
#define IDLISBOA        @"LIS"
#define IDSEVILLA       @"SVQ"
#define IDMADRID        @"MAD"
#define IDBARCELONA     @"BCN"
#define IDBILBAO        @"BIO"
#define IDMARSEILLE     @"MRS"
#define IDPARIS         @"PAR"
#define IDAMSTERDAM     @"AMS"
#define IDLONDON        @"LON"
#define IDZURICH        @"ZUR"
#define IDROMA          @"ROM"
#define IDMILANO        @"MIL"
#define IDMUNCHEN       @"MUN"
#define IDFRANKFURT     @"FRA"
#define IDHAMBURK       @"HAM"
#define IDWIEN          @"WIE"
#define IDKOBENHAVN     @"KOB"
#define IDGOTEBORG      @"GOT"
#define IDSTOCKHOLM     @"STO"
#define IDOSLO          @"OSL"
#define IDHELSINKI      @"HEL"
#define IDRIGA          @"RIG"
#define IDVILNIUS       @"VIL"
#define IDWARSZAWA      @"WAR"
#define IDKRAKOW        @"KRA"
#define IDBUDAPEST      @"BUD"
#define IDZAGREB        @"ZAG"
#define IDSPLIT         @"SPL"
#define IDBEOGRAD       @"BEO"
#define IDBUCURESTI     @"BUC"
#define IDSOFIA         @"SOF"
#define IDATHENS        @"ATH"
#define IDBODEAUX       @"BOR"
#define IDLYON          @"LYO"
#define IDPORTO         @"POR"




@interface SPEConstants : NSObject
 
@end
