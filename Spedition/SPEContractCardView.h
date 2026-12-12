//
//  SPEContractCardView.h
//  Spedition
//
//  Created by Hanzzo on 22.2.2014.
//  Copyright (c) 2014 Caputxa. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "SPEContractCard.h"
#import "SPETools.h"
#import "SPEBaloonView.h"
#import "SPERoundsLeftView.h"

@interface SPEContractCardView : UIView
@property (nonatomic) SPEContract *contract;
@property (nonatomic) BOOL selected;
@property (nonatomic) BOOL isLoadCandidate;
@property (nonatomic) BOOL isUnLoadCandidate;
@property (nonatomic) CurrencyCode currencyCode;
@property (nonatomic) BOOL inAuction;

//card labels:
@property (nonatomic) UILabel* companyLabel;
@property (nonatomic) UILabel* fromToLabel;
@property (nonatomic) UILabel* rewardLabel;
@property (nonatomic) UILabel* unitsLabel1;
@property (nonatomic) UILabel* unitsLabel2;
@property (nonatomic) UIImageView *truckView;
@property (nonatomic) UILabel* condtionsLabel;
@property (nonatomic) UILabel* newBadgeLabel;
@property (nonatomic) SPERoundsLeftView* roundsLeftLabel;

//buttons:
@property (nonatomic) UIButton* loadButton;
@property (nonatomic) UIButton* unloadButton;
@property (nonatomic) UIButton* auctionButton;
@property (nonatomic) BOOL useAuction;
@property (nonatomic) BOOL useExpiring;
@property (nonatomic) NSInteger expiring;

//state labels:
@property (nonatomic) UILabel* soldLabel;
@property (nonatomic) UILabel* loadedLabel;
@property (nonatomic) UILabel* deliveredLabel;
@property (nonatomic) UILabel* expiredLabel; //v1.1
@property (nonatomic) UILabel* delayedLabel;

//info
@property (nonatomic) SPEBaloonView* infoView;

- (id)initWithFrame:(CGRect)frame withContract:(SPEContract*)contract useAuction:(BOOL)auction expiring:(NSInteger)useExpiring withCurrencyCode:(CurrencyCode)currency;

//- (void)showInfoView;
//- (void)hideInfoView;


//localization
#define R_LOADED NSLocalizedStringFromTable(@"R_LOADED",@"SPEContractCardView",@"Loaded -- stamp on contract card")
#define R_AUCTION NSLocalizedStringFromTable(@"R_AUCTION",@"SPEContractCardView",@"Auction -- button")
#define R_ACQUIRE NSLocalizedStringFromTable(@"R_ACQUIRE",@"SPEContractCardView",@"Acquire -- button")
#define R_DELIVERED NSLocalizedStringFromTable(@"R_DELIVERED",@"SPEContractCardView",@"Delivered -- stamp on contract card")
#define R_EXPIRED NSLocalizedStringFromTable(@"R_EXPIRED",@"SPEContractCardView",@"R_EXPIRED -- stamp on contract card")
#define R_LOAD NSLocalizedStringFromTable(@"R_LOAD",@"SPEContractCardView",@"Load -- button")
#define R_UNLOAD NSLocalizedStringFromTable(@"R_UNLOAD",@"SPEContractCardView",@"Unload -- buttton")

#define R_PALLETS_1 NSLocalizedStringFromTable(@"R_PALLETS_1",@"SPEContractCardView",@"paleta")
#define R_PALLETS_234 NSLocalizedStringFromTable(@"R_PALLETS_234",@"SPEContractCardView",@"palety")
#define R_PALLETS_5_OR_MORE NSLocalizedStringFromTable(@"R_PALLETS_5_OR_MORE",@"SPEContractCardView",@"palet")
#define R_NEW NSLocalizedStringFromTable(@"R_NEW",@"SPEContractCardView",@"NEW!")


@end
