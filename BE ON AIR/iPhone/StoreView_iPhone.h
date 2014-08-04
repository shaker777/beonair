//
//  StoreView_iPhone.h
//  Speakermate
//
//  Created by Alexander Troitsky on 10.06.12.
//  Copyright (c) 2012 shaker@me.com. All rights reserved.
//

#import <UIKit/UIKit.h>
#import "CellStore.h"
#import "LocalizationSystem.h"
#import "BeonairIAPHelper.h"
#import <StoreKit/StoreKit.h>
#import "MBProgressHUD.h"

@protocol StoreDelegate;
@interface StoreView_iPhone : UIViewController <UINavigationBarDelegate, UITableViewDelegate, UITableViewDataSource>
{
    id <StoreDelegate> __unsafe_unretained delegate;
    NSArray *itemsArray;
    NSArray *itemsDescriptonArray;
    IBOutlet UITableView *itemsTable;
    IBOutlet CellStore *cellStore;
    IBOutlet UIView *footerView; 
    IBOutlet UIButton *restoreButton;
    NSString *header;
    
    NSArray *_products;
    
    MBProgressHUD *_hud;
    
    //UIProgressView *restoreProgressView;
    //float restoreCounter;

    
}

@property(nonatomic, unsafe_unretained) id <StoreDelegate> delegate;
@property (nonatomic, strong) NSString *header;
@property (retain) MBProgressHUD *hud;

- (IBAction) buyButtonTapped:(id)sender;
- (IBAction) restorePurchases:(id)sender;


@end
@protocol StoreDelegate <NSObject>

- (void)storeViewController:(StoreView_iPhone *)storeViewController didStore:(BOOL) store;

@end