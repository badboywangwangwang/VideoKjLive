//
//  CLLocation+sino.h
//  yunbaolive
//
//  Created by ybRRR on 2019/12/9.
//  Copyright © 2019 cat. All rights reserved.
//

#import <CoreLocation/CoreLocation.h>
//  earth（国外 WGS84）, mars（国内 GCJ-02）, bearPaw（百度 BD-09） 坐标系间相互转换

NS_ASSUME_NONNULL_BEGIN

@interface CLLocation (sino)


- (CLLocation*)locationMarsFromEarth:(double)lat lngs:(double)lng;
//- (CLLocation*)locationEarthFromMars; // 未实现

- (CLLocation*)locationBearPawFromMars:(double)lat lngs:(double)lng;
- (CLLocation*)locationMarsFromBearPaw:(double)lat lngs:(double)lng;

@end

NS_ASSUME_NONNULL_END
